import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/orders/data/order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

String requestKindLabel(AppLocalizations l10n, RequestKind kind) =>
    switch (kind) {
      RequestKind.cancelOrder => l10n.requestKindCancelOrder,
      RequestKind.cancelLine => l10n.requestKindCancelLine,
      RequestKind.report => l10n.requestKindReport,
    };

String requestReasonLabel(AppLocalizations l10n, RequestReason reason) =>
    switch (reason) {
      RequestReason.changedMind => l10n.reasonChangedMind,
      RequestReason.mistake => l10n.reasonMistake,
      RequestReason.tooSlow => l10n.reasonTooSlow,
      RequestReason.damaged => l10n.reasonDamaged,
      RequestReason.missing => l10n.reasonMissing,
      RequestReason.incorrect => l10n.reasonIncorrect,
      RequestReason.notAsDescribed => l10n.reasonNotAsDescribed,
      RequestReason.other => l10n.reasonOther,
    };

String requestStatusLabel(AppLocalizations l10n, RequestStatus status) =>
    switch (status) {
      RequestStatus.pending => l10n.requestStatusPending,
      RequestStatus.accepted => l10n.requestStatusAccepted,
      RequestStatus.refused => l10n.requestStatusRefused,
      RequestStatus.disputed => l10n.requestStatusDisputed,
      RequestStatus.resolved => l10n.requestStatusResolved,
      RequestStatus.withdrawn => l10n.requestStatusWithdrawn,
    };

/// The buyer writes a request (P2-06, scope 3.11): a cancellation of the
/// order or of one product before shipment, or a problem report after
/// delivery with photos and maybe a return.
class RequestFormScreen extends ConsumerStatefulWidget {
  const RequestFormScreen({
    required this.orderId,
    required this.report,
    super.key,
  });

  final String orderId;

  /// A problem report after delivery; otherwise a cancellation.
  final bool report;

  @override
  ConsumerState<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends ConsumerState<RequestFormScreen> {
  final _requestId = const Uuid().v4();
  final _details = TextEditingController();
  RequestReason? _reason;
  String? _purchaseId;
  bool _wantsReturn = false;
  List<String> _photos = [];
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(orderProvider(widget.orderId)).value;
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final kind = widget.report
        ? RequestKind.report
        : (_purchaseId == null
              ? RequestKind.cancelOrder
              : RequestKind.cancelLine);
    // One product can be taken out only before the seller prepares the
    // order, and never the last one.
    final lineChoice =
        widget.report ||
        (summary.order.acceptsLines && summary.lines.length > 1);
    final ready =
        _reason != null && _details.text.trim().length >= 3 && !_sending;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.report ? l10n.requestReport : l10n.requestCancelOrder,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          if (lineChoice)
            DropdownButtonFormField<String?>(
              key: const Key('requestProduct'),
              initialValue: _purchaseId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.requestWhichProduct),
              items: [
                DropdownMenuItem(child: Text(l10n.requestAllProducts)),
                for (final line in summary.lines)
                  DropdownMenuItem(
                    value: line.purchaseId,
                    child: Text(
                      '#${line.code} ${line.title}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() {
                _purchaseId = v;
                if (_reason != null && !reasonsFor(kind).contains(_reason)) {
                  _reason = null;
                }
              }),
            ),
          AppSpacing.fieldGap,
          Text(l10n.requestReason),
          RadioGroup<RequestReason>(
            groupValue: _reason,
            onChanged: (v) => setState(() => _reason = v),
            child: Column(
              children: [
                for (final r in reasonsFor(kind))
                  RadioListTile<RequestReason>(
                    key: Key('reason-${r.name}'),
                    contentPadding: EdgeInsets.zero,
                    value: r,
                    title: Text(requestReasonLabel(l10n, r)),
                  ),
              ],
            ),
          ),
          AppSpacing.fieldGap,
          TextField(
            key: const Key('requestDetails'),
            controller: _details,
            maxLength: 500,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(labelText: l10n.requestDetails),
            onChanged: (_) => setState(() {}),
          ),
          if (widget.report) ...[
            AppSpacing.fieldGap,
            CheckboxListTile(
              key: const Key('requestWantsReturn'),
              contentPadding: EdgeInsets.zero,
              value: _wantsReturn,
              title: Text(l10n.requestWantsReturn),
              onChanged: (v) => setState(() => _wantsReturn = v ?? false),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (i, p) in _photos.indexed)
                  InputChip(
                    avatar: CircleAvatar(backgroundImage: photoImage(p)),
                    label: Text('${i + 1}'),
                    onDeleted: () =>
                        setState(() => _photos = [..._photos]..removeAt(i)),
                  ),
                if (_photos.length < maxRequestPhotos)
                  ActionChip(
                    key: const Key('requestAddPhoto'),
                    avatar: const Icon(Icons.add_a_photo_outlined),
                    label: Text(l10n.requestAddPhoto),
                    onPressed: () => unawaited(_addPhoto()),
                  ),
              ],
            ),
          ],
          AppSpacing.actionGap,
          FilledButton(
            key: const Key('requestSend'),
            onPressed: ready ? () => unawaited(_send(kind)) : null,
            child: Text(l10n.requestSend),
          ),
        ],
      ),
    );
  }

  Future<void> _addPhoto() async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pick(fromCamera: true);
    if (path != null && mounted) setState(() => _photos = [..._photos, path]);
  }

  Future<void> _send(RequestKind kind) async {
    final buyerId = ref.read(currentUserProvider).value?.id;
    if (buyerId == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    final result = await ref
        .read(orderRepositoryProvider)
        .openRequest(
          requestId: _requestId,
          orderId: widget.orderId,
          buyerId: buyerId,
          kind: kind,
          reason: _reason!,
          details: _details.text,
          purchaseId: _purchaseId,
          photoUrls: _photos,
          wantsReturn: _wantsReturn,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    switch (result) {
      case Ok():
        messenger.showSnackBar(SnackBar(content: Text(l10n.requestSent)));
        context.pop();
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(failureText(l10n, failure))),
        );
    }
  }
}

/// The buyer's requests on an order and what each side can do next.
class OrderRequestsSection extends ConsumerWidget {
  const OrderRequestsSection({
    required this.summary,
    required this.userId,
    super.key,
  });

  final OrderSummary summary;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final order = summary.order;
    final asBuyer = order.buyerId == userId;
    final now = DateTime.now();
    final canOpen = asBuyer && summary.openRequest == null;
    final reportable = canReport(order, summary.reportUntil, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in summary.requests)
          _RequestCard(request: r, summary: summary, userId: userId),
        if (canOpen && canRequestCancel(order.status))
          TextButton.icon(
            key: const Key('requestCancel'),
            icon: const Icon(Icons.cancel_outlined),
            label: Text(l10n.requestCancelOrder),
            onPressed: () => unawaited(
              context.push(AppRoutes.newRequestFor(order.id, report: false)),
            ),
          ),
        if (canOpen && reportable) ...[
          TextButton.icon(
            key: const Key('requestReport'),
            icon: const Icon(Icons.report_problem_outlined),
            label: Text(l10n.requestReport),
            onPressed: () => unawaited(
              context.push(AppRoutes.newRequestFor(order.id, report: true)),
            ),
          ),
          Text(
            l10n.requestReportUntil(
              DateFormat('dd/MM/yyyy').format(summary.reportUntil!),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({
    required this.request,
    required this.summary,
    required this.userId,
  });

  final OrderRequest request;
  final OrderSummary summary;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final r = request;
    final asSeller = r.sellerId == userId;
    final asBuyer = r.buyerId == userId;
    final line = summary.lines.where((l) => l.purchaseId == r.purchaseId);
    return Card(
      key: Key('request-${r.id}'),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              requestKindLabel(l10n, r.kind),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              requestStatusLabel(l10n, r.status),
              key: Key('requestStatus-${r.id}'),
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 4),
            Text(
              [
                requestReasonLabel(l10n, r.reason),
                if (line.isNotEmpty) '#${line.first.code} ${line.first.title}',
                if (r.wantsReturn) l10n.requestWantsReturn,
              ].join(' · '),
            ),
            Text(r.details),
            if (r.photoUrls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (final p in r.photoUrls)
                      CircleAvatar(radius: 22, backgroundImage: photoImage(p)),
                  ],
                ),
              ),
            if (r.sellerNote case final note?)
              Text(l10n.requestSellerNote(note)),
            if (r.refundMillimes case final refund?)
              Text(l10n.requestRefund(formatMillimes(refund))),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  key: Key('requestMessages-${r.id}'),
                  onPressed: () => unawaited(
                    context.push(
                      AppRoutes.requestMessagesFor(summary.order.id, r.id),
                    ),
                  ),
                  child: Text(l10n.requestMessages),
                ),
                if (asBuyer && r.status == RequestStatus.pending)
                  TextButton(
                    key: const Key('requestWithdraw'),
                    onPressed: () => unawaited(
                      _run(
                        context,
                        l10n.requestStatusWithdrawn,
                        (repo) => repo.withdrawRequest(
                          requestId: r.id,
                          buyerId: userId,
                        ),
                      ),
                    ),
                    child: Text(l10n.requestWithdraw),
                  ),
                if (asBuyer && r.status == RequestStatus.refused)
                  TextButton(
                    key: const Key('requestEscalate'),
                    onPressed: () => unawaited(
                      _run(
                        context,
                        l10n.requestEscalated,
                        (repo) => repo.escalateRequest(
                          requestId: r.id,
                          buyerId: userId,
                        ),
                      ),
                    ),
                    child: Text(l10n.requestEscalate),
                  ),
                if (asSeller && r.status == RequestStatus.pending) ...[
                  FilledButton(
                    key: const Key('requestAccept'),
                    onPressed: () => unawaited(_answer(context, accept: true)),
                    child: Text(l10n.requestAccept),
                  ),
                  OutlinedButton(
                    key: const Key('requestRefuse'),
                    onPressed: () => unawaited(_answer(context, accept: false)),
                    child: Text(l10n.requestRefuse),
                  ),
                ],
                if (asSeller && r.status == RequestStatus.accepted)
                  FilledButton(
                    key: const Key('requestResolve'),
                    onPressed: () => unawaited(_resolve(context)),
                    child: Text(l10n.requestResolve),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _answer(BuildContext context, {required bool accept}) async {
    final l10n = AppLocalizations.of(context);
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: accept ? l10n.requestAccept : l10n.requestRefuse,
        label: accept ? l10n.requestAcceptNote : l10n.requestRefuseHint,
        minLength: accept ? 0 : 3,
        maxLength: 300,
      ),
    );
    if (note == null || !context.mounted) return;
    await _run(
      context,
      l10n.requestAnswered,
      (repo) => repo.answerRequest(
        requestId: request.id,
        sellerId: userId,
        accept: accept,
        note: note,
      ),
    );
  }

  Future<void> _resolve(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final amount = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: l10n.requestResolve,
        label: l10n.requestRefundAmount,
        minLength: 1,
        maxLength: 12,
        number: true,
      ),
    );
    if (amount == null || !context.mounted) return;
    final millimes = parseDinars(amount);
    if (millimes == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.ruleInvalidRequest)));
      return;
    }
    await _run(
      context,
      l10n.requestResolved,
      (repo) => repo.resolveRequest(
        requestId: request.id,
        sellerId: userId,
        refundMillimes: millimes,
      ),
    );
  }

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
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.minLength,
    required this.maxLength,
    this.number = false,
  });

  final String title;
  final String label;
  final int minLength;
  final int maxLength;
  final bool number;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const Key('requestDialogField'),
        controller: _text,
        maxLength: widget.maxLength,
        keyboardType: widget.number
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        decoration: InputDecoration(labelText: widget.label),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('requestDialogSubmit'),
          onPressed: _text.text.trim().length < widget.minLength
              ? null
              : () => Navigator.of(context).pop(_text.text),
          child: Text(l10n.requestSend),
        ),
      ],
    );
  }
}

/// Buyer and seller talk about one request (scope 3.11 "communicate with the
/// seller to resolve order issues").
class RequestMessagesScreen extends ConsumerStatefulWidget {
  const RequestMessagesScreen({
    required this.orderId,
    required this.requestId,
    super.key,
  });

  final String orderId;
  final String requestId;

  @override
  ConsumerState<RequestMessagesScreen> createState() =>
      _RequestMessagesScreenState();
}

class _RequestMessagesScreenState extends ConsumerState<RequestMessagesScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final messages =
        ref.watch(requestMessagesProvider(widget.requestId)).value ??
        const <RequestMessage>[];
    final times = DateFormat('dd/MM HH:mm');
    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestMessages)),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(child: Text(l10n.requestNoMessages))
                : ListView(
                    key: const Key('requestMessageList'),
                    padding: const EdgeInsets.all(AppSpacing.page),
                    children: [
                      for (final m in messages)
                        Align(
                          alignment: m.authorId == me
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          child: Card(
                            key: Key('requestMessage-${m.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.body),
                                  Text(
                                    times.format(m.createdAt),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.page,
                8,
                4,
                8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('requestMessageField'),
                      controller: _text,
                      maxLength: 500,
                      decoration: InputDecoration(
                        hintText: l10n.requestMessageHint,
                        counterText: '',
                        contentPadding: AppSpacing.hintField,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('requestMessageSend'),
                    icon: const Icon(Icons.send),
                    tooltip: l10n.requestSend,
                    onPressed: me == null ? null : () => unawaited(_send(me)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _send(String me) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(orderRepositoryProvider)
        .sendRequestMessage(
          requestId: widget.requestId,
          userId: me,
          body: _text.text,
        );
    if (!mounted) return;
    switch (result) {
      case Ok():
        _text.clear();
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(failureText(l10n, failure))),
        );
    }
  }
}
