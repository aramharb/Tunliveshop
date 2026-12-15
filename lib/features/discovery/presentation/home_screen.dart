import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

part 'home_screen.g.dart';

/// Lives for the home feed: on now first (most viewers), then upcoming.
@riverpod
Future<List<LiveSession>> homeLives(Ref ref) async {
  final result = await ref
      .watch(liveRepositoryProvider)
      .search(const LiveFilter());
  return switch (result) {
    Ok(:final value) => value.items,
    Err() => const [],
  };
}

/// Buyer home (scope 14): what is live now and what is coming.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lives = ref.watch(homeLivesProvider);
    final all = lives.value ?? const <LiveSession>[];
    final now = all.where((l) => l.status == LiveStatus.live).toList();
    final soon = all.where((l) => l.status == LiveStatus.scheduled).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('homeSearch'),
            icon: const Icon(Icons.search),
            onPressed: () => context.go(AppRoutes.discover),
          ),
        ],
      ),
      body: lives.isLoading && all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ref.refresh(homeLivesProvider.future),
              child: ListView(
                children: [
                  if (all.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(child: Text(l10n.discoveryEmpty)),
                    ),
                  if (now.isNotEmpty)
                    _Title(
                      key: const Key('homeLiveNow'),
                      text: l10n.homeLiveNow,
                    ),
                  for (final live in now) LiveTile(live: live),
                  if (soon.isNotEmpty)
                    _Title(
                      key: const Key('homeUpcoming'),
                      text: l10n.homeUpcoming,
                    ),
                  for (final live in soon) LiveTile(live: live),
                ],
              ),
            ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
