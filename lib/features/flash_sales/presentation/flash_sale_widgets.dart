import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller settings for one flash sale.
typedef FlashSaleSetup = ({
  FlashDiscountKind kind,
  int value,
  int quantity,
  int minutes,
});

/// Asks the seller for the sale settings, then starts it (which pins the
/// product). One id per confirmed sale, so a retry starts it once.
Future<void> startFlashSaleFlow(
  BuildContext context,
  WidgetRef ref, {
  required String liveId,
  required SellerItem item,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final user = ref.read(authRepositoryProvider).currentUser;
  final setup = await showDialog<FlashSaleSetup>(
    context: context,
    builder: (_) => FlashSaleSetupDialog(item: item),
  );
  if (setup == null || user == null) return;
  final result = await ref
      .read(flashSaleRepositoryProvider)
      .start(
        saleId: const Uuid().v4(),
        callerId: user.id,
        liveId: liveId,
        itemId: item.id,
        kind: setup.kind,
        value: setup.value,
        quantity: setup.quantity,
        duration: Duration(minutes: setup.minutes),
      );
  if (result case Err(:final failure)) {
    messenger.showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
  }
}

class FlashSaleSetupDialog extends StatefulWidget {
  const FlashSaleSetupDialog({required this.item, super.key});

  final SellerItem item;

  @override
  State<FlashSaleSetupDialog> createState() => _FlashSaleSetupDialogState();
}

class _FlashSaleSetupDialogState extends State<FlashSaleSetupDialog> {
  final TextEditingController _value = TextEditingController(text: '20');
  final TextEditingController _quantity = TextEditingController(text: '1');
  FlashDiscountKind _kind = FlashDiscountKind.percent;
  int _minutes = 5;
  bool _invalid = false;

  @override
  void dispose() {
    _value.dispose();
    _quantity.dispose();
    super.dispose();
  }

  /// The discount as the rules take it: a whole percentage, or millimes.
  int _discount() => switch (_kind) {
    FlashDiscountKind.percent => int.tryParse(_value.text.trim()) ?? 0,
    FlashDiscountKind.amount => parseDinars(_value.text) ?? 0,
  };

  Result<int> _check() => checkFlashSale(
    priceMillimes: widget.item.priceMillimes,
    stock: widget.item.stock,
    kind: _kind,
    value: _discount(),
    quantity: int.tryParse(_quantity.text.trim()) ?? 0,
    minutes: _minutes,
  );

  void _submit() {
    if (_check() is Err) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop<FlashSaleSetup>((
      kind: _kind,
      value: _discount(),
      quantity: int.parse(_quantity.text.trim()),
      minutes: _minutes,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preview = switch (_check()) {
      Ok(:final value) => l10n.flashPreview(formatMillimes(value)),
      Err() => null,
    };
    return AlertDialog(
      title: Text(
        '${formatProductCode(widget.item.code)} · ${widget.item.title}',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(formatMillimes(widget.item.priceMillimes)),
            Wrap(
              spacing: 6,
              children: [
                for (final kind in FlashDiscountKind.values)
                  ChoiceChip(
                    key: Key('flashKind-${kind.name}'),
                    label: Text(switch (kind) {
                      FlashDiscountKind.percent => l10n.flashKindPercent,
                      FlashDiscountKind.amount => l10n.flashKindAmount,
                    }),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() {
                      _kind = kind;
                      _value.text = kind == FlashDiscountKind.percent
                          ? '20'
                          : '';
                    }),
                  ),
              ],
            ),
            if (_kind == FlashDiscountKind.percent)
              Wrap(
                spacing: 6,
                children: [
                  for (final p in flashPercentPicks)
                    ChoiceChip(
                      key: Key('flashPercent-$p'),
                      label: Text('$p%'),
                      selected: _value.text.trim() == '$p',
                      onSelected: (_) => setState(() => _value.text = '$p'),
                    ),
                ],
              ),
            TextField(
              key: const Key('flashValue'),
              controller: _value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _kind == FlashDiscountKind.percent
                    ? l10n.flashValuePercent
                    : l10n.flashValueAmount,
              ),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              key: const Key('flashQuantity'),
              controller: _quantity,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.flashQuantity),
              onChanged: (_) => setState(() {}),
            ),
            Text(l10n.flashDuration),
            Wrap(
              spacing: 6,
              children: [
                for (final m in flashSaleMinutes)
                  ChoiceChip(
                    key: Key('flashMinutes-$m'),
                    label: Text(l10n.flashMinutes(m)),
                    selected: _minutes == m,
                    onSelected: (_) => setState(() => _minutes = m),
                  ),
              ],
            ),
            if (preview != null)
              Text(
                preview,
                key: const Key('flashPreview'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            if (_invalid)
              Text(
                l10n.ruleInvalidFlashSale,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('flashSaleGo'),
          onPressed: _submit,
          child: Text(l10n.flashSaleGo),
        ),
      ],
    );
  }
}

/// The running flash sale for everyone in the live: the product, the
/// regular and sale prices, pieces left and the countdown. Hidden once the
/// sale is over, so the regular price shows again. The seller can stop it.
class FlashSalePanel extends ConsumerStatefulWidget {
  const FlashSalePanel({
    required this.liveId,
    required this.asSeller,
    super.key,
  });

  final String liveId;
  final bool asSeller;

  @override
  ConsumerState<FlashSalePanel> createState() => _FlashSalePanelState();
}

class _FlashSalePanelState extends ConsumerState<FlashSalePanel> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _end(FlashSale sale) async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    await ref
        .read(flashSaleRepositoryProvider)
        .end(callerId: user.id, saleId: sale.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sale = ref.watch(latestFlashSaleProvider(widget.liveId)).value;
    final now = ref.read(appClockProvider)();
    if (sale == null || !sale.isRunning(now)) return const SizedBox.shrink();
    final items = ref.watch(sellerItemsProvider(sale.sellerId)).value;
    final item = items?.where((i) => i.id == sale.itemId).firstOrNull;
    final left = sale.endsAt.difference(now);
    final seconds = (left.inMilliseconds / 1000).ceil();
    final clock =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: const Key('flashSalePanel'),
      color: scheme.tertiaryContainer,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.bolt, color: scheme.onTertiaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.flashSaleTitle(item?.title ?? ''),
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formatMillimes(sale.regularPriceMillimes),
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        formatMillimes(sale.salePriceMillimes),
                        key: const Key('flashSalePrice'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(l10n.flashOff(sale.percentOff)),
                    ],
                  ),
                  Text(
                    l10n.flashLeft(sale.left),
                    key: const Key('flashSaleLeft'),
                  ),
                ],
              ),
            ),
            Chip(
              key: const Key('flashSaleCountdown'),
              avatar: const Icon(Icons.timer_outlined, size: 18),
              label: Text(clock),
            ),
            if (widget.asSeller)
              IconButton(
                key: const Key('flashSaleEnd'),
                tooltip: l10n.flashSaleEnd,
                icon: const Icon(Icons.stop_circle_outlined),
                onPressed: () => unawaited(_end(sale)),
              ),
          ],
        ),
      ),
    );
  }
}
