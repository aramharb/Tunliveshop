import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/shopping_mode.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';
import 'package:souk_live/features/seller_application/presentation/seller_application_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Apply to sell and follow the answer (P2-08, scope 2.1).
class SellerApplicationScreen extends ConsumerStatefulWidget {
  const SellerApplicationScreen({super.key});

  @override
  ConsumerState<SellerApplicationScreen> createState() =>
      _SellerApplicationScreenState();
}

class _SellerApplicationScreenState
    extends ConsumerState<SellerApplicationScreen> {
  bool _applyAgain = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final app = ref.watch(mySellerApplicationProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sellerApplyTitle)),
      body: switch (app) {
        AsyncData(:final value) =>
          value == null ||
                  (_applyAgain && value.status == ApplicationStatus.refused)
              ? _ApplicationForm(key: ValueKey(value?.id))
              : _StatusView(
                  application: value,
                  onApplyAgain: () => setState(() => _applyAgain = true),
                ),
        AsyncError() => Center(child: Text(l10n.ruleInvalidRequest)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Where the user's latest application stands.
class _StatusView extends ConsumerWidget {
  const _StatusView({required this.application, required this.onApplyAgain});

  final SellerApplication application;
  final VoidCallback onApplyAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (icon, text) = switch (application.status) {
      ApplicationStatus.pending => (
        Icons.hourglass_top,
        l10n.sellerStatusPending,
      ),
      ApplicationStatus.approved => (
        Icons.verified_outlined,
        l10n.sellerStatusApproved,
      ),
      ApplicationStatus.refused => (
        Icons.cancel_outlined,
        l10n.sellerStatusRefused,
      ),
    };
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        ListTile(
          key: Key('applicationStatus-${application.status.name}'),
          leading: Icon(icon),
          title: Text(text),
          subtitle: Text(application.shopName),
        ),
        if (application.ownerNote != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Text(
              l10n.sellerStatusReason(application.ownerNote!),
              key: const Key('applicationReason'),
            ),
          ),
        AppSpacing.actionGap,
        if (application.status == ApplicationStatus.refused)
          FilledButton(
            key: const Key('applyAgain'),
            onPressed: onApplyAgain,
            child: Text(l10n.sellerApplyAgain),
          ),
        if (application.status == ApplicationStatus.approved)
          FilledButton(
            key: const Key('startSelling'),
            onPressed: () {
              ref.read(shoppingModeProvider.notifier).set(shopping: false);
              context.go(AppRoutes.studio);
            },
            child: Text(l10n.sellerStartSelling),
          ),
      ],
    );
  }
}

class _ApplicationForm extends ConsumerStatefulWidget {
  const _ApplicationForm({super.key});

  @override
  ConsumerState<_ApplicationForm> createState() => _ApplicationFormState();
}

enum _Photo { front, back, selfie }

class _ApplicationFormState extends ConsumerState<_ApplicationForm> {
  final _form = GlobalKey<FormState>();
  final _applicationId = const Uuid().v4();
  final _shopName = TextEditingController();
  late final _phone = TextEditingController(
    text: ref.read(currentUserProvider).value?.phone ?? '',
  );
  final _businessName = TextEditingController();
  final _registration = TextEditingController();
  Governorate? _governorate;
  BusinessKind _kind = BusinessKind.individual;
  final Map<_Photo, String> _photos = {};
  bool _busy = false;

  @override
  void dispose() {
    _shopName.dispose();
    _phone.dispose();
    _businessName.dispose();
    _registration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v?.trim().length ?? 0) < 2 ? l10n.fieldRequired : null;
    final company = _kind == BusinessKind.company;
    final ready =
        !_busy &&
        _photos.containsKey(_Photo.front) &&
        _photos.containsKey(_Photo.back);
    return Form(
      key: _form,
      child: ListView(
        key: const Key('applicationForm'),
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Text(l10n.sellerApplyIntro),
          AppSpacing.fieldGap,
          TextFormField(
            key: const Key('applyShopName'),
            controller: _shopName,
            maxLength: 60,
            decoration: InputDecoration(labelText: l10n.sellerApplyShopName),
            validator: required,
          ),
          AppSpacing.fieldGap,
          TextFormField(
            key: const Key('applyPhone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l10n.sellerApplyPhone,
              hintText: l10n.profilePhoneHint,
            ),
            validator: (v) => normalizeTunisianPhone(v ?? '') == null
                ? l10n.ruleInvalidPhone
                : null,
          ),
          AppSpacing.fieldGap,
          DropdownButtonFormField<Governorate>(
            key: const Key('applyGovernorate'),
            isExpanded: true,
            initialValue: _governorate,
            decoration: InputDecoration(labelText: l10n.sellerApplyGovernorate),
            items: [
              for (final g in Governorate.values)
                DropdownMenuItem(value: g, child: Text(g.label)),
            ],
            onChanged: (g) => setState(() => _governorate = g),
            validator: (g) => g == null ? l10n.fieldRequired : null,
          ),
          AppSpacing.fieldGap,
          SegmentedButton<BusinessKind>(
            key: const Key('applyKind'),
            segments: [
              ButtonSegment(
                value: BusinessKind.individual,
                label: Text(l10n.sellerApplyKindIndividual),
              ),
              ButtonSegment(
                value: BusinessKind.company,
                label: Text(
                  l10n.sellerApplyKindCompany,
                  key: const Key('applyKindCompany'),
                ),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          if (company) ...[
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('applyBusinessName'),
              controller: _businessName,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: l10n.sellerApplyBusinessName,
              ),
              validator: required,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('applyRegistration'),
              controller: _registration,
              maxLength: 30,
              decoration: InputDecoration(
                labelText: l10n.sellerApplyRegistration,
              ),
              validator: (v) =>
                  (v?.trim().length ?? 0) < 3 ? l10n.fieldRequired : null,
            ),
          ],
          AppSpacing.fieldGap,
          for (final p in _Photo.values)
            ListTile(
              key: Key('applyPhoto-${p.name}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                _photos[p] == null
                    ? Icons.add_a_photo_outlined
                    : Icons.check_circle_outline,
              ),
              title: Text(switch (p) {
                _Photo.front => l10n.sellerApplyIdFront,
                _Photo.back => l10n.sellerApplyIdBack,
                _Photo.selfie => l10n.sellerApplySelfie,
              }),
              onTap: () => unawaited(_pick(p)),
            ),
          Text(
            l10n.sellerApplyPrivacy,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          AppSpacing.actionGap,
          FilledButton(
            key: const Key('applySend'),
            onPressed: ready ? () => unawaited(_send(l10n)) : null,
            child: Text(l10n.sellerApplySend),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(_Photo photo) async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pick(fromCamera: true);
    if (path != null && mounted) setState(() => _photos[photo] = path);
  }

  Future<void> _send(AppLocalizations l10n) async {
    final userId = ref.read(currentUserProvider).value?.id;
    if (userId == null || !(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(sellerApplicationRepositoryProvider)
        .submit(
          applicationId: _applicationId,
          userId: userId,
          draft: ApplicationDraft(
            shopName: _shopName.text,
            phone: _phone.text,
            governorate: _governorate!,
            businessKind: _kind,
            businessName: _businessName.text,
            registrationNumber: _registration.text,
            idFrontPath: _photos[_Photo.front]!,
            idBackPath: _photos[_Photo.back]!,
            selfiePath: _photos[_Photo.selfie],
          ),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.sellerApplySent,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}
