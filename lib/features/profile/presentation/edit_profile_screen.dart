import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Edits name, username, phone and profile picture (scope 3.1).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _phone;
  String? _avatar;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepositoryProvider).currentUser;
    _name = TextEditingController(text: user?.displayName ?? '');
    _username = TextEditingController(text: user?.username ?? '');
    _phone = TextEditingController(
      text: user?.phone?.replaceFirst('+216', '') ?? '',
    );
    _avatar = user?.avatarUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pick(fromCamera: fromCamera);
    if (path != null && mounted) setState(() => _avatar = path);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    final result = await ref
        .read(profileRepositoryProvider)
        .updateProfile(
          userId: user.id,
          displayName: _name.text,
          username: _username.text,
          phone: _phone.text,
          avatarUrl: _avatar,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.saved)));
        context.pop();
      case Err(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileEdit)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundImage: photoImage(_avatar),
                child: _avatar == null
                    ? const Icon(Icons.person_outline, size: 40)
                    : null,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton.icon(
                  key: const Key('avatarGallery'),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.profilePhotoGallery),
                  onPressed: () => unawaited(_pickPhoto(fromCamera: false)),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.profilePhotoCamera),
                  onPressed: () => unawaited(_pickPhoto(fromCamera: true)),
                ),
              ],
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('nameField'),
              controller: _name,
              decoration: InputDecoration(labelText: l10n.profileName),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('usernameField'),
              controller: _username,
              decoration: InputDecoration(
                labelText: l10n.profileUsername,
                prefixText: '@',
                helperText: l10n.profileUsernameHelp,
              ),
              validator: (v) => isValidUsername((v ?? '').trim().toLowerCase())
                  ? null
                  : l10n.ruleInvalidUsername,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('phoneField'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.profilePhone,
                prefixText: '+216 ',
                hintText: l10n.profilePhoneHint,
              ),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return null;
                return normalizeTunisianPhone(value) == null
                    ? l10n.ruleInvalidPhone
                    : null;
              },
            ),
            AppSpacing.actionGap,
            FilledButton(
              key: const Key('saveProfile'),
              onPressed: _saving ? null : () => unawaited(_save()),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
