import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The four languages as chips, each named in its own language, with the
/// current one selected. Used on the login screen, before entering the app.
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appLanguageChoiceProvider);
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 18),
            const SizedBox(width: 6),
            Text(l10n.appLanguage),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final language in AppLanguage.values)
              ChoiceChip(
                key: Key('language-${language.code}'),
                label: Text(language.nativeName),
                selected: language == current,
                onSelected: (_) => ref
                    .read(appLanguageChoiceProvider.notifier)
                    .choose(language),
              ),
          ],
        ),
      ],
    );
  }
}

/// The language row of the profile settings: shows the current language and
/// opens a sheet to change it at any time.
class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appLanguageChoiceProvider);
    return ListTile(
      key: const Key('languageTile'),
      leading: const Icon(Icons.language),
      title: Text(AppLocalizations.of(context).appLanguage),
      subtitle: Text(current.nativeName),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const _LanguageSheet(),
      ),
    );
  }
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appLanguageChoiceProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final language in AppLanguage.values)
            ListTile(
              key: Key('languageOption-${language.code}'),
              title: Text(language.nativeName),
              trailing: language == current ? const Icon(Icons.check) : null,
              selected: language == current,
              onTap: () {
                Navigator.of(context).pop();
                ref.read(appLanguageChoiceProvider.notifier).choose(language);
              },
            ),
        ],
      ),
    );
  }
}
