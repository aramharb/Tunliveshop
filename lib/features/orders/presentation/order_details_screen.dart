import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/orders/data/order_repository.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_request_screens.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/features/orders/presentation/shipping_label.dart';
import 'package:souk_live/features/reviews/presentation/review_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// One order, for its buyer (scope 3.10) or its seller (scope 2.15): status,
/// products, amounts, delivery, cash and history. The buyer confirms an open
/// order and the receipt of a delivered one; the seller confirms, moves the
/// order step by step (scope 11), records the cash, or cancels with a reason.
class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(orderProvider(orderId)).value;
    final me = ref.watch(currentUserProvider).value?.id;
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final order = summary.order;
    final asSeller = order.sellerId == me;
    final delivery = order.delivery;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderTitle(formatOrderNumber(order.number))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          if (me != null) _SeenMarker(summary: summary, userId: me),
          Chip(
            key: const Key('orderDetailsStatus'),
            label: Text(orderStatusLabel(l10n, order.status)),
          ),
          OrderTracker(summary: summary),
          if (summary.confirmBy case final by?)
            Text(
              l10n.orderConfirmBy(DateFormat('dd/MM HH:mm').format(by)),
              key: const Key('orderConfirmBy'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (order.cancelReason case final reason?)
            Text(l10n.orderCancelReason(reason)),
          if (order.statusNote case final note?)
            Text(l10n.orderStatusNote(note), key: const Key('orderStatusNote')),
          if (orderCashLine(l10n, summary) case final cash?)
            ListTile(
              key: const Key('orderCash'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.payments_outlined),
              title: Text(cash),
              trailing:
                  asSeller &&
                      order.settlementStatus == SettlementStatus.awaiting
                  ? TextButton(
                      key: const Key('settleOrder'),
                      onPressed: () => unawaited(
                        _run(
                          context,
                          l10n.settleDone,
                          (repo) =>
                              repo.settleOrder(orderId: orderId, sellerId: me!),
                        ),
                      ),
                      child: Text(l10n.settleOrder),
                    )
                  : null,
            ),
          const SizedBox(height: 8),
          Text(
            asSeller
                ? l10n.orderBuyer(summary.buyerName)
                : l10n.orderSeller(summary.sellerName),
          ),
          Text(
            order.liveId == null
                ? l10n.ordersOutsideLive
                : l10n.orderFromLive(summary.liveTitle),
            key: const Key('orderSource'),
          ),
          // Write to the other side about this order (P3-04).
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('messageAboutOrder'),
              icon: const Icon(Icons.chat_bubble_outline),
              label: Text(asSeller ? l10n.messageBuyer : l10n.messageSeller),
              onPressed: () => unawaited(
                context.push(
                  AppRoutes.threadWith(
                    asSeller ? order.buyerId : order.sellerId,
                    orderId: orderId,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OrderLines(
            order: summary,
            onCancelLine:
                asSeller && order.acceptsLines && summary.lines.length > 1
                ? (line) => unawaited(_cancelLine(context, me!, line))
                : null,
          ),
          if (asSeller)
            ListTile(
              key: const Key('sellerNote'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: Text(summary.sellerNote ?? l10n.sellerNoteAdd),
              subtitle: summary.sellerNote == null
                  ? null
                  : Text(l10n.sellerNote),
              onTap: () =>
                  unawaited(_editNote(context, me!, summary.sellerNote ?? '')),
            ),
          if (delivery != null) ...[
            const Divider(),
            ListTile(
              key: const Key('orderDeliveryAddress'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined),
              title: Text(delivery.recipientName),
              subtitle: Text(
                [
                  '${delivery.street}, ${delivery.delegation}, '
                      '${delivery.governorate.label}',
                  [delivery.phone, ?delivery.secondPhone].join(' · '),
                  ?delivery.instructions,
                ].join('\n'),
              ),
            ),
          ],
          if ((asSeller && canSetShipment(order.status)) ||
              order.carrier != null ||
              order.trackingNumber != null)
            ListTile(
              key: const Key('orderShipment'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.local_shipping_outlined),
              title: Text(l10n.shipmentTitle),
              subtitle: Text(
                order.carrier == null && order.trackingNumber == null
                    ? l10n.shipmentNone
                    : l10n.shipmentLine(
                        order.carrier ?? '-',
                        order.trackingNumber ?? '-',
                        order.packageCount,
                      ),
              ),
              onTap: asSeller && canSetShipment(order.status)
                  ? () => unawaited(_editShipment(context, me!, order))
                  : null,
            ),
          if (asSeller && delivery != null && canSetShipment(order.status))
            OutlinedButton.icon(
              key: const Key('printLabel'),
              icon: const Icon(Icons.print_outlined),
              label: Text(l10n.printLabel),
              onPressed: () => unawaited(_shareLabels(ref, l10n, summary)),
            ),
          AppSpacing.actionGap,
          if (!asSeller && order.status == OrderStatus.open)
            FilledButton(
              key: const Key('goCheckout'),
              onPressed: () =>
                  unawaited(context.push(AppRoutes.checkoutFor(order.id))),
              child: Text(l10n.orderGoCheckout),
            ),
          if (asSeller && order.status == OrderStatus.awaitingSeller) ...[
            if (delivery != null) Text(l10n.orderCallBuyer(delivery.phone)),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('sellerConfirm'),
              onPressed: () => unawaited(_confirm(context, ref, me!)),
              child: Text(l10n.sellerConfirmOrder),
            ),
          ],
          if (asSeller)
            for (final (i, to) in orderNextSteps(order.status).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.field),
                child: i == 0
                    ? FilledButton(
                        key: Key('step-${to.name}'),
                        onPressed: () =>
                            unawaited(_step(context, ref, me!, to, summary)),
                        child: Text(orderStepLabel(l10n, to)),
                      )
                    : OutlinedButton(
                        key: Key('step-${to.name}'),
                        onPressed: () =>
                            unawaited(_step(context, ref, me!, to, summary)),
                        child: Text(orderStepLabel(l10n, to)),
                      ),
              ),
          if (!asSeller && order.status == OrderStatus.delivered)
            FilledButton(
              key: const Key('confirmReceipt'),
              onPressed: () => unawaited(
                _run(
                  context,
                  l10n.receiptDone,
                  (repo) => repo.confirmReceipt(orderId: orderId, buyerId: me!),
                ),
              ),
              child: Text(l10n.confirmReceipt),
            ),
          if (asSeller && order.canCancel)
            TextButton(
              key: const Key('sellerCancel'),
              onPressed: () => unawaited(_cancel(context, ref, me!)),
              child: Text(l10n.sellerCancelOrder),
            ),
          if (me != null) OrderReviewSection(order: order, userId: me),
          if (me != null &&
              (summary.requests.isNotEmpty || order.buyerId == me))
            OrderRequestsSection(summary: summary, userId: me),
          if (summary.events.isNotEmpty) ...[
            const Divider(),
            Text(
              l10n.orderHistory,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final (i, e) in summary.events.reversed.indexed)
              ListTile(
                key: Key('orderEvent-$i'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(orderStatusLabel(l10n, e.status)),
                subtitle: e.note == null ? null : Text(e.note!),
                trailing: Text(DateFormat('dd/MM HH:mm').format(e.at)),
              ),
          ],
        ],
      ),
    );
  }

  /// Runs one order action and shows [done] or the failure.
  Future<void> _run(
    BuildContext context,
    String done,
    Future<Result<void>> Function(OrderRepository repo) action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(orderRepositoryProvider);
    final result = await action(repo);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => done,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _cancelLine(
    BuildContext context,
    String sellerId,
    OrderLine line,
  ) async {
    final l10n = AppLocalizations.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: l10n.cancelLineTitle,
        note: '#${line.code} ${line.title}\n${l10n.cancelLineNote}',
        hint: l10n.sellerCancelHint,
        submit: l10n.cancelLine,
        fieldKey: const Key('cancelLineReason'),
        submitKey: const Key('cancelLineSubmit'),
      ),
    );
    if (reason == null || !context.mounted) return;
    await _run(
      context,
      l10n.cancelLineDone,
      (repo) => repo.cancelOrderLine(
        orderId: orderId,
        purchaseId: line.purchaseId,
        sellerId: sellerId,
        reason: reason,
      ),
    );
  }

  Future<void> _editShipment(
    BuildContext context,
    String sellerId,
    Order order,
  ) async {
    final l10n = AppLocalizations.of(context);
    final got = await showDialog<(String, String, int)>(
      context: context,
      builder: (_) => _ShipmentDialog(order: order),
    );
    if (got == null || !context.mounted) return;
    final (carrier, tracking, packages) = got;
    await _run(
      context,
      l10n.shipmentSaved,
      (repo) => repo.setShipment(
        orderId: orderId,
        sellerId: sellerId,
        carrier: carrier,
        trackingNumber: tracking,
        packages: packages,
      ),
    );
  }

  Future<void> _shareLabels(
    WidgetRef ref,
    AppLocalizations l10n,
    OrderSummary summary,
  ) async {
    final bytes = await shippingLabelsPdf(l10n, summary);
    await ref
        .read(shareServiceProvider)
        .shareBytes(
          fileName:
              'fripilive-etiquette-${formatOrderNumber(summary.order.number)}'
              '.pdf',
          mimeType: 'application/pdf',
          bytes: bytes,
        );
  }

  Future<void> _editNote(
    BuildContext context,
    String sellerId,
    String current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: current),
    );
    if (note == null || !context.mounted) return;
    await _run(
      context,
      l10n.sellerNoteSaved,
      (repo) =>
          repo.saveSellerNote(orderId: orderId, sellerId: sellerId, note: note),
    );
  }

  /// One seller step; some ask for a reason, the cash or the restock first.
  Future<void> _step(
    BuildContext context,
    WidgetRef ref,
    String sellerId,
    OrderStatus to,
    OrderSummary summary,
  ) async {
    final l10n = AppLocalizations.of(context);
    String? note;
    int? cash;
    CashCollector? collectedBy;
    var restock = false;
    if (stepNeedsNote(to)) {
      note = await showDialog<String>(
        context: context,
        builder: (_) => _ReasonDialog(
          title: l10n.stepNoteTitle,
          hint: l10n.stepNoteHint,
          submit: l10n.stepSubmit,
          fieldKey: const Key('stepNote'),
          submitKey: const Key('stepSubmit'),
        ),
      );
      if (note == null) return;
    } else if (to == OrderStatus.delivered) {
      final got = await showDialog<(int, CashCollector)>(
        context: context,
        builder: (_) => _DeliverDialog(totalMillimes: summary.totalMillimes),
      );
      if (got == null) return;
      (cash, collectedBy) = got;
    } else if (to == OrderStatus.returned) {
      final got = await showDialog<bool>(
        context: context,
        builder: (_) => const _ReturnDialog(),
      );
      if (got == null) return;
      restock = got;
    }
    if (!context.mounted) return;
    await _run(
      context,
      l10n.stepDone,
      (repo) => repo.advanceOrder(
        orderId: orderId,
        sellerId: sellerId,
        to: to,
        note: note,
        cashMillimes: cash,
        collectedBy: collectedBy,
        restock: restock,
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref,
    String sellerId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(orderRepositoryProvider)
        .confirmOrder(orderId: orderId, sellerId: sellerId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.orderConfirmedDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    String sellerId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: l10n.sellerCancelTitle,
        note: l10n.sellerCancelNote,
        hint: l10n.sellerCancelHint,
        submit: l10n.sellerCancelSubmit,
        fieldKey: const Key('cancelReason'),
        submitKey: const Key('cancelSubmit'),
      ),
    );
    if (reason == null) return;
    final result = await ref
        .read(orderRepositoryProvider)
        .cancelOrder(orderId: orderId, sellerId: sellerId, reason: reason);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.orderCancelledDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}

/// Asks for a reason of 3 to 300 characters.
class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.hint,
    required this.submit,
    required this.fieldKey,
    required this.submitKey,
    this.note,
  });

  final String title;
  final String hint;
  final String submit;
  final String? note;
  final Key fieldKey;
  final Key submitKey;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.field,
      children: [
        if (widget.note case final note?) Text(note),
        TextField(
          key: widget.fieldKey,
          controller: _reason,
          maxLength: 300,
          decoration: InputDecoration(
            hintText: widget.hint,
            contentPadding: AppSpacing.hintField,
          ),
          onChanged: (_) => setState(() {}),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        key: widget.submitKey,
        onPressed: validCancelReason(_reason.text) == null
            ? null
            : () => Navigator.of(context).pop(_reason.text),
        child: Text(widget.submit),
      ),
    ],
  );
}

/// The cash collected on delivery (prefilled with the order total) and who
/// took it.
class _DeliverDialog extends StatefulWidget {
  const _DeliverDialog({required this.totalMillimes});

  final int totalMillimes;

  @override
  State<_DeliverDialog> createState() => _DeliverDialogState();
}

class _DeliverDialogState extends State<_DeliverDialog> {
  late final _amount = TextEditingController(
    text: millimesToInput(widget.totalMillimes),
  );
  CashCollector _by = CashCollector.courier;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cash = parseDinars(_amount.text);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.deliverTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.field,
        children: [
          TextField(
            key: const Key('cashAmount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.deliverAmount),
            onChanged: (_) => setState(() {}),
          ),
          RadioGroup<CashCollector>(
            groupValue: _by,
            onChanged: (v) => setState(() => _by = v ?? _by),
            child: Column(
              children: [
                RadioListTile<CashCollector>(
                  key: const Key('collectedByCourier'),
                  value: CashCollector.courier,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.collectedByCourier),
                ),
                RadioListTile<CashCollector>(
                  key: const Key('collectedBySeller'),
                  value: CashCollector.seller,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.collectedBySeller),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('deliverSubmit'),
          onPressed: cash == null
              ? null
              : () => Navigator.of(context).pop((cash, _by)),
          child: Text(l10n.stepSubmit),
        ),
      ],
    );
  }
}

/// The seller's private note; empty removes it.
class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.sellerNote),
      content: TextField(
        key: const Key('sellerNoteField'),
        controller: _note,
        maxLength: sellerNoteMaxLength,
        maxLines: 4,
        minLines: 2,
        decoration: const InputDecoration(contentPadding: AppSpacing.hintField),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('sellerNoteSave'),
          onPressed: () => Navigator.of(context).pop(_note.text),
          child: Text(l10n.sellerNoteSave),
        ),
      ],
    );
  }
}

/// Marks the order as seen while it shows a change its reader has not seen.
class _SeenMarker extends ConsumerStatefulWidget {
  const _SeenMarker({required this.summary, required this.userId});

  final OrderSummary summary;
  final String userId;

  @override
  ConsumerState<_SeenMarker> createState() => _SeenMarkerState();
}

class _SeenMarkerState extends ConsumerState<_SeenMarker> {
  @override
  void initState() {
    super.initState();
    _mark();
  }

  @override
  void didUpdateWidget(_SeenMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _mark();
  }

  void _mark() {
    if (!widget.summary.hasUpdate) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(orderRepositoryProvider)
            .markOrderSeen(
              orderId: widget.summary.order.id,
              userId: widget.userId,
            ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The delivery company, the tracking number and the package count.
class _ShipmentDialog extends StatefulWidget {
  const _ShipmentDialog({required this.order});

  final Order order;

  @override
  State<_ShipmentDialog> createState() => _ShipmentDialogState();
}

class _ShipmentDialogState extends State<_ShipmentDialog> {
  late final _carrier = TextEditingController(text: widget.order.carrier);
  late final _tracking = TextEditingController(
    text: widget.order.trackingNumber,
  );
  late int _packages = widget.order.packageCount;

  @override
  void dispose() {
    _carrier.dispose();
    _tracking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.shipmentTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.field,
        children: [
          TextField(
            key: const Key('shipmentCarrier'),
            controller: _carrier,
            maxLength: 60,
            decoration: InputDecoration(labelText: l10n.shipmentCarrier),
          ),
          TextField(
            key: const Key('shipmentTracking'),
            controller: _tracking,
            maxLength: 60,
            decoration: InputDecoration(labelText: l10n.shipmentTracking),
          ),
          DropdownButtonFormField<int>(
            key: const Key('shipmentPackages'),
            initialValue: _packages,
            decoration: InputDecoration(labelText: l10n.shipmentPackages),
            items: [
              for (var n = 1; n <= maxPackages; n++)
                DropdownMenuItem(value: n, child: Text('$n')),
            ],
            onChanged: (v) => setState(() => _packages = v ?? 1),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('shipmentSave'),
          onPressed: () =>
              Navigator.of(context)
                  .pop((_carrier.text, _tracking.text, _packages)),
          child: Text(l10n.shipmentSave),
        ),
      ],
    );
  }
}

/// Confirms a return, with the products back in stock by default.
class _ReturnDialog extends StatefulWidget {
  const _ReturnDialog();

  @override
  State<_ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<_ReturnDialog> {
  bool _restock = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.returnTitle),
      content: CheckboxListTile(
        key: const Key('restock'),
        value: _restock,
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.returnRestock),
        onChanged: (v) => setState(() => _restock = v ?? true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('stepSubmit'),
          onPressed: () => Navigator.of(context).pop(_restock),
          child: Text(l10n.stepSubmit),
        ),
      ],
    );
  }
}
