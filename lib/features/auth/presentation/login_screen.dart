import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/language_picker.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/auth/data/auth_repository.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Sign-in. Google is the only real sign-in (ADR 0006) and is wired in
/// Milestone 4. The buyer, seller and admin test buttons exist only outside prod.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _busy = false;

  Future<void> _devSignIn(
    Future<Result<AppUser>> Function(AuthRepository) signIn,
  ) async {
    setState(() => _busy = true);
    final result = await signIn(ref.read(authRepositoryProvider));
    if (!mounted) return;
    setState(() => _busy = false);
    if (result case Err(:final failure)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failureText(AppLocalizations.of(context), failure)),
        ),
      );
    }
    // On success the router redirect moves on by itself.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(appEnvProvider);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The language is chosen before entering the app.
                const LanguagePicker(),
                const SizedBox(height: 32),
                Icon(Icons.live_tv, size: 72, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  l10n.loginTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(l10n.loginSubtitle, textAlign: TextAlign.center),
                const SizedBox(height: 32),
                // Wired to Supabase Auth in Milestone 4.
                OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.login),
                  label: Text(l10n.loginGoogle),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.loginGoogleSoon,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                if (env.devLoginEnabled) ...[
                  const SizedBox(height: 32),
                  FilledButton(
                    key: const Key('devLoginBuyer'),
                    onPressed: _busy
                        ? null
                        : () => _devSignIn((a) => a.signInDev(asSeller: false)),
                    child: Text(l10n.loginDevBuyer),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    key: const Key('devLoginSeller'),
                    onPressed: _busy
                        ? null
                        : () => _devSignIn((a) => a.signInDev(asSeller: true)),
                    child: Text(l10n.loginDevSeller),
                  ),
                  if (env.adminEnabled) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      key: const Key('devLoginAdmin'),
                      onPressed: _busy
                          ? null
                          : () => _devSignIn((a) => a.signInDevAdmin()),
                      child: Text(l10n.loginDevAdmin),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
