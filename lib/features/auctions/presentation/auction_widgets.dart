import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auctions/presentation/auction_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller settings for one auction.
typedef AuctionSetup = ({
  int startPriceMillimes,
  int minIncrementMillimes,
  Duration duration,
  AuctionMode mode,
});

/// Asks the seller for the auction settings, then starts it (which pins the
/// product). Used from the live shop and to restart an unsold auction.
Future<void> startAuctionFlow(
  BuildContext context,
  WidgetRef ref, {
  required String liveId,
  required SellerItem item,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final user = ref.read(authRepositoryProvider).currentUser;
  final setup = await showDialog<AuctionSetup>(
    context: context,
    builder: (_) => AuctionSetupDialog(item: item),
  );
  if (setup == null || user == null) return;
  final result = await ref
      .read(auctionRepositoryProvider)
      .startAuction(
        callerId: user.id,
        liveId: liveId,
        itemId: item.id,
        startPriceMillimes: setup.startPriceMillimes,
        minIncrementMillimes: setup.minIncrementMillimes,
        duration: setup.duration,
        mode: setup.mode,
      );
  if (result case Err(:final failure)) {
    messenger.showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
  }
}

class AuctionSetupDialog extends StatefulWidget {
  const AuctionSetupDialog({required this.item, super.key});

  final SellerItem item;

  @override
  State<AuctionSetupDialog> createState() => _AuctionSetupDialogState();
}

class _AuctionSetupDialogState extends State<AuctionSetupDialog> {
  late final TextEditingController _start = TextEditingController(
    text: millimesToInput(widget.item.priceMillimes),
  );
  final TextEditingController _increment = TextEditingController(text: '1');
  int _seconds = 30;
  AuctionMode _mode = AuctionMode.standard;
  bool _invalid = false;

  @override
  void dispose() {
    _start.dispose();
    _increment.dispose();
    super.dispose();
  }

  void _submit() {
    final start = parseDinars(_start.text) ?? 0;
    final increment = parseDinars(_increment.text) ?? 0;
    final duration = Duration(seconds: _seconds);
    if (validateAuctionSetup(
      startPriceMillimes: start,
      minIncrementMillimes: increment,
      duration: duration,
    ) is Err) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop<AuctionSetup>((
      startPriceMillimes: start,
      minIncrementMillimes: increment,
      duration: duration,
      mode: _mode,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        '${formatProductCode(widget.item.code)} · ${widget.item.title}',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.field,
          children: [
            TextField(
              key: const Key('auctionStartPrice'),
              controller: _start,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.auctionStartPrice),
            ),
            TextField(
              key: const Key('auctionIncrement'),
              controller: _increment,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.auctionIncrement),
            ),
            Text(l10n.auctionDuration),
            Wrap(
              spacing: 6,
              children: [
                for (final s in auctionDurationsSeconds)
                  ChoiceChip(
                    key: Key('auctionDuration-$s'),
                    label: Text(l10n.auctionSeconds(s)),
                    selected: _seconds == s,
                    onSelected: (_) => setState(() => _seconds = s),
                  ),
              ],
            ),
            SegmentedButton<AuctionMode>(
              key: const Key('auctionMode'),
              segments: [
                ButtonSegment(
                  value: AuctionMode.standard,
                  label: Text(l10n.auctionStandard),
                ),
                ButtonSegment(
                  value: AuctionMode.suddenDeath,
                  label: Text(l10n.auctionSuddenDeath),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (v) => setState(() => _mode = v.single),
            ),
            Text(
              l10n.auctionModeHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_invalid)
              Text(
                l10n.ruleInvalidAuction,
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
          key: const Key('auctionGo'),
          onPressed: _submit,
          child: Text(l10n.auctionStart),
        ),
      ],
    );
  }
}

/// The running auction (or its result) for everyone in the live: product,
/// highest bid and bidder, number of bidders and countdown. Buyers bid here;
/// the seller can restart an unsold auction.
class AuctionPanel extends ConsumerWidget {
  const AuctionPanel({required this.liveId, required this.asSeller, super.key});

  final String liveId;
  final bool asSeller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auction = ref.watch(latestAuctionProvider(liveId)).value;
    final pinnedId = ref.watch(pinnedItemProvider(liveId)).value?.id;
    if (auction == null) return const SizedBox.shrink();
    // A finished auction stays visible while its product is still on show.
    if (auction.status != AuctionStatus.running && pinnedId != auction.itemId) {
      return const SizedBox.shrink();
    }
    return Card(
      key: const Key('auctionPanel'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: _AuctionBody(auction: auction, asSeller: asSeller),
      ),
    );
  }
}

class _AuctionBody extends ConsumerWidget {
  const _AuctionBody({required this.auction, required this.asSeller});

  final Auction auction;
  final bool asSeller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final item = ref.watch(itemProvider(auction.itemId)).value;
    final me = ref.watch(currentUserProvider).value?.id;
    final leader = auction.highestBidderId;
    final leaderName = leader == null
        ? ''
        : ref.watch(userNameProvider(leader));
    final price = auction.highestBidMillimes;
    final running = auction.status == AuctionStatus.running;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(Icons.gavel, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item == null
                    ? ''
                    : '${formatProductCode(item.code)} · ${item.title}',
                style: theme.textTheme.titleSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (running) AuctionCountdown(auction: auction),
          ],
        ),
        const SizedBox(height: 4),
        if (running) ...[
          Text(
            price == null
                ? l10n.auctionNoBid(formatMillimes(auction.startPriceMillimes))
                : l10n.auctionCurrentBid(formatMillimes(price)),
            key: const Key('auctionPrice'),
            style: theme.textTheme.titleMedium,
          ),
          Text(
            [
              if (leader != null)
                leader == me
                    ? l10n.auctionYouLead
                    : l10n.auctionLeader(leaderName),
              l10n.auctionBidders(auction.bidderCount),
            ].join(' · '),
            key: const Key('auctionLeader'),
          ),
          if (!asSeller && me != null && me != auction.sellerId)
            _BidControls(auction: auction, bidderId: me),
        ] else
          _AuctionResult(
            auction: auction,
            me: me,
            leaderName: leaderName,
            asSeller: asSeller,
            item: item,
          ),
      ],
    );
  }
}

class _AuctionResult extends ConsumerWidget {
  const _AuctionResult({
    required this.auction,
    required this.me,
    required this.leaderName,
    required this.asSeller,
    required this.item,
  });

  final Auction auction;
  final String? me;
  final String leaderName;
  final bool asSeller;
  final SellerItem? item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final price = formatMillimes(auction.highestBidMillimes ?? 0);
    final text = switch (auction.status) {
      AuctionStatus.sold when auction.highestBidderId == me =>
        l10n.auctionYouWon(price),
      AuctionStatus.sold => l10n.auctionWon(leaderName, price),
      _ => l10n.auctionUnsold,
    };
    return Row(
      children: [
        Expanded(child: Text(text, key: const Key('auctionResult'))),
        if (asSeller &&
            auction.status == AuctionStatus.unsold &&
            item != null &&
            item!.stock > 0)
          TextButton(
            key: const Key('restartAuction'),
            onPressed: () => unawaited(
              startAuctionFlow(
                context,
                ref,
                liveId: auction.liveId,
                item: item!,
              ),
            ),
            child: Text(l10n.auctionRestart),
          ),
      ],
    );
  }
}

/// Seconds left, from the server's deadline. At zero it asks the server to
/// close the auction; the server refuses if its own clock says not yet.
class AuctionCountdown extends ConsumerStatefulWidget {
  const AuctionCountdown({
    required this.auction,
    this.compact = false,
    super.key,
  });

  final Auction auction;

  /// Red "00:07" over the video (live room), instead of a chip.
  final bool compact;

  @override
  ConsumerState<AuctionCountdown> createState() => _AuctionCountdownState();
}

class _AuctionCountdownState extends ConsumerState<AuctionCountdown> {
  Timer? _timer;
  String? _closingId;
  DateTime? _lastEnd;
  bool _extended = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(AuctionCountdown old) {
    super.didUpdateWidget(old);
    final end = widget.auction.endsAt;
    _extended = _lastEnd != null && end.isAfter(_lastEnd!);
    _lastEnd = end;
  }

  void _tick() {
    if (!mounted) return;
    final a = widget.auction;
    final left = a.endsAt.difference(ref.read(appClockProvider)());
    if (left <= Duration.zero && _closingId != a.id) {
      _closingId = a.id;
      unawaited(ref.read(auctionRepositoryProvider).closeAuction(a.id));
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    _lastEnd ??= widget.auction.endsAt;
    final left = widget.auction.endsAt.difference(ref.read(appClockProvider)());
    final seconds = left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
    if (widget.compact) {
      final mm = (seconds ~/ 60).toString().padLeft(2, '0');
      final ss = (seconds % 60).toString().padLeft(2, '0');
      return Text(
        '$mm:$ss',
        key: const Key('auctionCountdown'),
        style: const TextStyle(
          color: Color(0xFFFF4D6A),
          fontWeight: FontWeight.w700,
          fontSize: 18,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_extended)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: Text(
              l10n.auctionExtended,
              style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
            ),
          ),
        Chip(
          key: const Key('auctionCountdown'),
          avatar: const Icon(Icons.timer_outlined, size: 18),
          label: Text(l10n.auctionSeconds(seconds)),
        ),
      ],
    );
  }
}

class _BidControls extends ConsumerStatefulWidget {
  const _BidControls({required this.auction, required this.bidderId});

  final Auction auction;
  final String bidderId;

  @override
  ConsumerState<_BidControls> createState() => _BidControlsState();
}

class _BidControlsState extends ConsumerState<_BidControls> {
  final TextEditingController _custom = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  Future<void> _bid(int amount) async {
    setState(() => _sending = true);
    final ok = await placeBidFlow(
      context,
      ref,
      auction: widget.auction,
      bidderId: widget.bidderId,
      amountMillimes: amount,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) _custom.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = minNextBid(widget.auction);
    final leading = widget.auction.highestBidderId == widget.bidderId;
    final auto = ref.watch(myAutoBidProvider(widget.auction.id)).value;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: 8,
            children: [
              FilledButton(
                key: const Key('bidMin'),
                onPressed: _sending || leading ? null : () => _bid(next),
                child: Text(l10n.auctionBidButton(formatMillimes(next))),
              ),
              Expanded(
                child: TextField(
                  key: const Key('bidCustom'),
                  controller: _custom,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: l10n.auctionCustomBid,
                  ),
                ),
              ),
              IconButton.filledTonal(
                key: const Key('bidSend'),
                tooltip: l10n.auctionSend,
                icon: const Icon(Icons.send),
                onPressed: _sending || leading
                    ? null
                    : () {
                        final amount = parseDinars(_custom.text);
                        if (amount != null) unawaited(_bid(amount));
                      },
              ),
            ],
          ),
          Row(
            children: [
              if (auto != null) ...[
                Expanded(
                  child: Text(
                    l10n.autoBidMine(formatMillimes(auto.maxMillimes)),
                    key: const Key('autoBidMine'),
                  ),
                ),
                IconButton(
                  key: const Key('autoBidCancel'),
                  tooltip: l10n.autoBidCancel,
                  icon: const Icon(Icons.close),
                  onPressed: () => unawaited(
                    ref
                        .read(auctionRepositoryProvider)
                        .cancelAutoBid(
                          auctionId: widget.auction.id,
                          bidderId: widget.bidderId,
                        ),
                  ),
                ),
              ] else
                const Spacer(),
              TextButton.icon(
                key: const Key('autoBidOpen'),
                icon: const Icon(Icons.autorenew),
                label: Text(l10n.autoBidOpen),
                onPressed: _sending ? null : () => unawaited(_openAuto(auto)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openAuto(AutoBid? current) async {
    setState(() => _sending = true);
    await autoBidFlow(
      context,
      ref,
      auction: widget.auction,
      bidderId: widget.bidderId,
      current: current,
    );
    if (mounted) setState(() => _sending = false);
  }
}

/// Places one bid and tells the bidder how it went; true when it was taken.
/// One id per tap: a retry is stored once (FE-15).
Future<bool> placeBidFlow(
  BuildContext context,
  WidgetRef ref, {
  required Auction auction,
  required String bidderId,
  required int amountMillimes,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref
      .read(auctionRepositoryProvider)
      .placeBid(
        bidId: const Uuid().v4(),
        auctionId: auction.id,
        bidderId: bidderId,
        amountMillimes: amountMillimes,
      );
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok() => l10n.auctionBidPlaced,
        Err(:final failure) => failureText(l10n, failure),
      }),
    ),
  );
  return result is Ok;
}

/// Asks for the most the bidder will pay, then sets their automatic bid;
/// true when it was saved.
Future<bool> autoBidFlow(
  BuildContext context,
  WidgetRef ref, {
  required Auction auction,
  required String bidderId,
  AutoBid? current,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final max = await showDialog<int>(
    context: context,
    builder: (_) =>
        MaxBidDialog(floor: minNextBid(auction), current: current?.maxMillimes),
  );
  if (max == null) return false;
  final result = await ref
      .read(auctionRepositoryProvider)
      .setAutoBid(auctionId: auction.id, bidderId: bidderId, maxMillimes: max);
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok() => l10n.autoBidSaved,
        Err(:final failure) => failureText(l10n, failure),
      }),
    ),
  );
  return result is Ok;
}

/// Asks for the most the bidder will pay; returns it in millimes. Used for
/// automatic bids (P4-01) and, with [preBid], for pre-bids (P4-02).
class MaxBidDialog extends StatefulWidget {
  const MaxBidDialog({
    required this.floor,
    this.current,
    this.preBid = false,
    super.key,
  });

  final int floor;
  final int? current;
  final bool preBid;

  @override
  State<MaxBidDialog> createState() => _MaxBidDialogState();
}

class _MaxBidDialogState extends State<MaxBidDialog> {
  late final TextEditingController _max = TextEditingController(
    text: millimesToInput(widget.current ?? widget.floor),
  );

  @override
  void dispose() {
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.preBid ? l10n.preBidTitle : l10n.autoBidTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.field,
        children: [
          Text(widget.preBid ? l10n.preBidHelp : l10n.autoBidHelp),
          TextField(
            key: const Key('autoBidMax'),
            controller: _max,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.autoBidMax),
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('autoBidSave'),
          onPressed: () {
            final amount = parseDinars(_max.text);
            if (amount != null) Navigator.of(context).pop(amount);
          },
          child: Text(l10n.autoBidSave),
        ),
      ],
    );
  }
}
