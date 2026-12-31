import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/messages/presentation/message_providers.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/offers/presentation/offer_card.dart';
import 'package:souk_live/features/offers/presentation/offer_providers.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Opens the conversation with [otherId] over the current screen, so a
/// buyer who just pressed Buy in a live can ask the shop about the product
/// while the live goes on behind (2026-12-17). The next message carries
/// [itemId] and [orderId]; the buyer can take them off.
Future<void> showThreadSheet(
  BuildContext context, {
  required String otherId,
  String? itemId,
  String? orderId,
}) => showModalBottomSheet<void>(
  useRootNavigator: true,
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (context) => FractionallySizedBox(
    heightFactor: 0.72,
    child: DecoratedBox(
      // A thin edge so the black sheet stands apart from the live behind.
      position: DecorationPosition.foreground,
      decoration: const BoxDecoration(
        border: Border.fromBorderSide(BorderSide(color: Colors.white24)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: ThreadScreen(
          key: const Key('buyChat'),
          otherId: otherId,
          itemId: itemId,
          orderId: orderId,
          inSheet: true,
        ),
      ),
    ),
  ),
);

/// The conversation with [otherId] (P3-04): messages, a product or order
/// reference, block and report. [orderId] and [itemId] start the next
/// message about that order or product.
class ThreadScreen extends ConsumerStatefulWidget {
  const ThreadScreen({
    required this.otherId,
    this.orderId,
    this.itemId,
    this.inSheet = false,
    super.key,
  });

  final String otherId;
  final String? orderId;
  final String? itemId;

  /// Shown over a live: a close button and a hint about the product.
  final bool inSheet;

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  final _text = TextEditingController();
  late String? _orderId = widget.orderId;
  late String? _itemId = widget.itemId;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? get _me => ref.read(currentUserProvider).value?.id;

  void _markRead() {
    final me = _me;
    if (me == null) return;
    unawaited(
      ref
          .read(messageRepositoryProvider)
          .markRead(userId: me, otherId: widget.otherId),
    );
  }

  /// The seller of this conversation, as in `send_message`: between two shops
  /// the other person. Otherwise either may sell (ADR 0022): the seller of the
  /// order, the owner of the product, the seller of the latest conversation,
  /// then the other person when they have a shop, else me.
  String? _sellerId(String? me) {
    if (me == null) return null;
    final other = widget.otherId;
    final otherShop = ref.watch(shopProvider(other)).value != null;
    if (otherShop && ref.watch(shopProvider(me)).value != null) return other;
    final conversations = ref.watch(myConversationsProvider).value ?? const [];
    for (final id in [
      if (_orderId case final id?)
        ref.watch(orderProvider(id)).value?.order.sellerId,
      if (_itemId case final id?) ref.watch(itemProvider(id)).value?.sellerId,
      // Newest first.
      conversations.where((c) => c.otherOf(me) == other).firstOrNull?.sellerId,
    ]) {
      if (id == me || id == other) return id;
    }
    return otherShop ? other : me;
  }

  Future<void> _send() async {
    final me = _me;
    if (me == null || _sending) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    final r = await ref
        .read(messageRepositoryProvider)
        .send(
          id: const Uuid().v4(),
          senderId: me,
          to: widget.otherId,
          body: _text.text,
          itemId: _itemId,
          orderId: _orderId,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    switch (r) {
      case Ok():
        _text.clear();
        setState(() {
          _itemId = null;
          _orderId = null;
        });
      case Err(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  Future<void> _pickItem(String sellerId) async {
    final picked = await showModalBottomSheet<String>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (context) => _ItemPicker(sellerId: sellerId),
    );
    if (picked != null && mounted) setState(() => _itemId = picked);
  }

  Future<void> _report(String me) async {
    final l10n = AppLocalizations.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _ReportDialog(),
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    final r = await ref
        .read(messageRepositoryProvider)
        .report(reporterId: me, userId: widget.otherId, reason: reason);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          Ok() => l10n.messageReportDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final name = ref.watch(personNameProvider(widget.otherId)).value ?? '';
    final messages =
        ref.watch(threadProvider(widget.otherId)).value ?? const [];
    final offers = {
      for (final o
          in ref.watch(directOffersProvider(widget.otherId)).value ??
              const <PriceOffer>[])
        o.id: o,
    };
    // Messages are oldest first, so the last step of each offer wins.
    final latestStep = {for (final m in messages) ?m.offerId: m.id};
    final blocked = ref.watch(iBlockedProvider(widget.otherId)).value ?? false;
    final sellerId = _sellerId(me);
    // Opening the thread, and each new message while it is open, reads it.
    ref.listen(threadProvider(widget.otherId), (_, _) => _markRead());

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.inSheet,
        title: Text(name),
        actions: [
          if (widget.inSheet)
            IconButton(
              key: const Key('closeBuyChat'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(Icons.keyboard_arrow_down),
              onPressed: () => Navigator.of(context).pop(),
            ),
          if (me != null)
            PopupMenuButton<String>(
              key: const Key('threadMenu'),
              onSelected: (choice) async {
                if (choice == 'report') return _report(me);
                await ref
                    .read(messageRepositoryProvider)
                    .setBlocked(
                      userId: me,
                      otherId: widget.otherId,
                      blocked: !blocked,
                    );
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const Key('messageBlock'),
                  value: 'block',
                  child: Text(
                    blocked ? l10n.messageUnblock : l10n.messageBlock,
                  ),
                ),
                PopupMenuItem(
                  key: const Key('messageReport'),
                  value: 'report',
                  child: Text(l10n.messageReport),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          if (blocked)
            MaterialBanner(
              key: const Key('blockedBanner'),
              content: Text(l10n.messageBlockedBanner),
              actions: const [SizedBox.shrink()],
            ),
          Expanded(
            child: ListView(
              key: const Key('threadList'),
              reverse: true,
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                for (final m in messages.reversed)
                  _Bubble(
                    message: m,
                    mine: m.senderId == me,
                    offer: offers[m.offerId],
                    latestStep: latestStep[m.offerId] == m.id,
                  ),
              ],
            ),
          ),
          if (_orderId case final orderId?)
            _PendingChip(
              key: const Key('pendingOrder'),
              child: _OrderLabel(orderId: orderId),
              onRemove: () => setState(() => _orderId = null),
            ),
          if (_itemId case final itemId?)
            _PendingChip(
              key: const Key('pendingItem'),
              child: _ItemLabel(itemId: itemId),
              onRemove: () => setState(() => _itemId = null),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                sellerId == null ? AppSpacing.page : 4,
                4,
                4,
                8,
              ),
              child: Row(
                children: [
                  if (sellerId != null)
                    IconButton(
                      key: const Key('messageAttachItem'),
                      tooltip: l10n.messageAttachItem,
                      icon: const Icon(Icons.sell_outlined),
                      onPressed: () => unawaited(_pickItem(sellerId)),
                    ),
                  Expanded(
                    child: TextField(
                      key: const Key('messageInput'),
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: maxMessageLength,
                      decoration: InputDecoration(
                        hintText: widget.inSheet && _itemId != null
                            ? l10n.buyChatHint
                            : l10n.messageHint,
                        counterText: '',
                        contentPadding: AppSpacing.hintField,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('messageSend'),
                    tooltip: l10n.messageSend,
                    icon: const Icon(Icons.send),
                    onPressed: _sending ? null : () => unawaited(_send()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.offer,
    required this.latestStep,
  });

  final DirectMessage message;
  final bool mine;

  /// The offer this message is a step of; null when its product is gone.
  final PriceOffer? offer;
  final bool latestStep;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final itemId = message.itemId;
    final orderId = message.orderId;
    return Align(
      key: Key('message-${message.id}'),
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (orderId != null) _OrderLabel(orderId: orderId),
            if (itemId != null) _ItemLabel(itemId: itemId),
            switch ((message.offerEvent, offer)) {
              (final event?, final offer?) => OfferCard(
                offer: offer,
                event: event,
                latest: latestStep,
              ),
              (_?, null) => Text(
                AppLocalizations.of(context).offerCardAmount(message.body),
              ),
              (null, _) => Text(message.body),
            },
          ],
        ),
      ),
    );
  }
}

/// "#012 Robe a7mar · 25.000 DT" for a product reference.
class _ItemLabel extends ConsumerWidget {
  const _ItemLabel({required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemProvider(itemId)).value;
    if (item == null) return const SizedBox.shrink();
    return Text(
      '${formatProductCode(item.code)} ${item.title} · '
      '${formatMillimes(item.priceMillimes)}',
      style: Theme.of(context).textTheme.labelLarge,
    );
  }
}

class _OrderLabel extends ConsumerWidget {
  const _OrderLabel({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final number = ref.watch(orderProvider(orderId)).value?.order.number;
    if (number == null) return const SizedBox.shrink();
    return Text(
      l10n.messageAboutOrder(formatOrderNumber(number)),
      style: Theme.of(context).textTheme.labelLarge,
    );
  }
}

class _PendingChip extends StatelessWidget {
  const _PendingChip({required this.child, required this.onRemove, super.key});

  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
    child: Row(
      children: [
        Expanded(child: child),
        IconButton(icon: const Icon(Icons.close), onPressed: onRemove),
      ],
    ),
  );
}

class _ItemPicker extends ConsumerWidget {
  const _ItemPicker({required this.sellerId});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = [
      for (final i
          in ref.watch(sellerItemsProvider(sellerId)).value ?? const [])
        if (i.status == ItemStatus.active) i,
    ];
    return ListView(
      shrinkWrap: true,
      children: [
        ListTile(title: Text(l10n.messagePickItem)),
        for (final i in items)
          ListTile(
            key: Key('pickItem-${i.id}'),
            title: Text('${formatProductCode(i.code)} ${i.title}'),
            trailing: Text(formatMillimes(i.priceMillimes)),
            onTap: () => Navigator.of(context).pop(i.id),
          ),
      ],
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.messageReport),
      content: TextField(
        key: const Key('reportReason'),
        controller: _reason,
        maxLength: 500,
        decoration: const InputDecoration(contentPadding: AppSpacing.hintField),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('reportSend'),
          onPressed: () => Navigator.of(context).pop(_reason.text),
          child: Text(l10n.messageReport),
        ),
      ],
    );
  }
}
