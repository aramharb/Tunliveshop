import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/coupons/presentation/coupon_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's discount codes (scope 2.10): make one, see how often it was
/// used, switch it off.
class CouponsScreen extends ConsumerWidget {
  const CouponsScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final me = ref.read(currentUserProvider).value?.id;
    final setup = await showDialog<_CouponSetup>(
      context: context,
      builder: (_) => const _NewCouponDialog(),
    );
    if (setup == null || me == null) return;
    final result = await ref
        .read(couponRepositoryProvider)
        .create(
          id: const Uuid().v4(),
          sellerId: me,
          code: setup.code,
          kind: setup.kind,
          value: setup.value,
          minSubtotalMillimes: setup.minSubtotal,
          maxUses: setup.maxUses,
          oncePerBuyer: setup.oncePerBuyer,
          followersOnly: setup.followersOnly,
          returningOnly: setup.returningOnly,
          days: setup.days,
        );
    if (result case Err(:final failure)) {
      messenger.showSnackBar(
        SnackBar(content: Text(failureText(l10n, failure))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final coupons = ref.watch(myCouponsProvider).value;
    final now = ref.read(appClockProvider)();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.couponsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newCoupon'),
        icon: const Icon(Icons.add),
        label: Text(l10n.couponNew),
        onPressed: () => unawaited(_create(context, ref)),
      ),
      body: switch (coupons) {
        null => const Center(child: CircularProgressIndicator()),
        [] => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.couponsEmpty,
              key: const Key('couponsEmpty'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        final list => ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [for (final c in list) _CouponTile(coupon: c, now: now)],
        ),
      },
    );
  }
}

class _CouponTile extends ConsumerWidget {
  const _CouponTile({required this.coupon, required this.now});

  final Coupon coupon;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = coupon;
    final off = switch (c.kind) {
      DiscountKind.percent => l10n.flashOff(c.value),
      DiscountKind.amount => '-${formatMillimes(c.value)}',
    };
    final details = [
      off,
      if (c.minSubtotalMillimes > 0)
        l10n.couponMinShort(formatMillimes(c.minSubtotalMillimes)),
      if (c.followersOnly) l10n.couponFollowersShort,
      if (c.returningOnly) l10n.couponReturningShort,
      if (c.maxUses case final max?)
        l10n.couponUsesOf(c.uses, max)
      else
        l10n.couponUses(c.uses),
      if (c.isValidAt(now))
        l10n.couponExpires(DateFormat('dd/MM/yyyy').format(c.expiresAt))
      else
        l10n.couponOff,
    ];
    return SwitchListTile(
      key: Key('coupon-${c.code}'),
      title: Text(c.code, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(details.join(' · ')),
      value: c.active,
      onChanged: (active) => unawaited(
        ref
            .read(couponRepositoryProvider)
            .setActive(id: c.id, sellerId: c.sellerId, active: active),
      ),
    );
  }
}

typedef _CouponSetup = ({
  String code,
  DiscountKind kind,
  int value,
  int minSubtotal,
  int? maxUses,
  bool oncePerBuyer,
  bool followersOnly,
  bool returningOnly,
  int days,
});

class _NewCouponDialog extends StatefulWidget {
  const _NewCouponDialog();

  @override
  State<_NewCouponDialog> createState() => _NewCouponDialogState();
}

class _NewCouponDialogState extends State<_NewCouponDialog> {
  final _code = TextEditingController();
  final _value = TextEditingController(text: '10');
  final _min = TextEditingController();
  final _maxUses = TextEditingController();
  DiscountKind _kind = DiscountKind.percent;
  int _days = 7;
  bool _once = true;
  bool _followers = false;
  bool _returning = false;
  bool _invalid = false;

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _min.dispose();
    _maxUses.dispose();
    super.dispose();
  }

  void _submit() {
    final value = switch (_kind) {
      DiscountKind.percent => int.tryParse(_value.text.trim()) ?? 0,
      DiscountKind.amount => parseDinars(_value.text) ?? 0,
    };
    final minText = _min.text.trim();
    final min = minText.isEmpty ? 0 : (parseDinars(minText) ?? -1);
    final maxText = _maxUses.text.trim();
    final maxUses = maxText.isEmpty ? null : (int.tryParse(maxText) ?? 0);
    if (checkCouponSetup(
      code: _code.text,
      kind: _kind,
      value: value,
      minSubtotalMillimes: min,
      maxUses: maxUses,
      days: _days,
    ) is Err) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop<_CouponSetup>((
      code: normalizeCouponCode(_code.text),
      kind: _kind,
      value: value,
      minSubtotal: min,
      maxUses: maxUses,
      oncePerBuyer: _once,
      followersOnly: _followers,
      returningOnly: _returning,
      days: _days,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.couponNew),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.field,
          children: [
            TextField(
              key: const Key('couponCode'),
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l10n.couponCodeLabel),
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final kind in DiscountKind.values)
                  ChoiceChip(
                    key: Key('couponKind-${kind.name}'),
                    label: Text(switch (kind) {
                      DiscountKind.percent => l10n.flashKindPercent,
                      DiscountKind.amount => l10n.flashKindAmount,
                    }),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            TextField(
              key: const Key('couponValue'),
              controller: _value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _kind == DiscountKind.percent
                    ? l10n.flashValuePercent
                    : l10n.flashValueAmount,
              ),
            ),
            TextField(
              key: const Key('couponMin'),
              controller: _min,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.couponMinLabel),
            ),
            TextField(
              key: const Key('couponMaxUses'),
              controller: _maxUses,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.couponMaxUsesLabel),
            ),
            Text(l10n.couponDaysLabel),
            Wrap(
              spacing: 6,
              children: [
                for (final d in couponDayPicks)
                  ChoiceChip(
                    key: Key('couponDays-$d'),
                    label: Text(l10n.couponDays(d)),
                    selected: _days == d,
                    onSelected: (_) => setState(() => _days = d),
                  ),
              ],
            ),
            SwitchListTile(
              key: const Key('couponOnce'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.couponOnce),
              value: _once,
              onChanged: (v) => setState(() => _once = v),
            ),
            SwitchListTile(
              key: const Key('couponFollowers'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.couponFollowers),
              value: _followers,
              onChanged: (v) => setState(() => _followers = v),
            ),
            SwitchListTile(
              key: const Key('couponReturning'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.couponReturning),
              value: _returning,
              onChanged: (v) => setState(() => _returning = v),
            ),
            if (_invalid)
              Text(
                l10n.ruleInvalidCoupon,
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
          key: const Key('couponCreate'),
          onPressed: _submit,
          child: Text(l10n.couponCreate),
        ),
      ],
    );
  }
}
