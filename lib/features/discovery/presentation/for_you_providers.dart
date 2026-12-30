import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/label_index.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';

part 'for_you_providers.g.dart';

/// "Lik inti" on the Accueil (P4-21): products picked from the buyer's
/// searches, views, bookmarks, purchases and followed sellers.
@Riverpod(retry: _noRetry)
Future<List<FeedProduct>> forYouProducts(Ref ref) async {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return const [];
  final result = await ref.watch(browsingRepositoryProvider).forYou(userId: me);
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}

Duration? _noRetry(int retryCount, Object error) => null;

/// Adds a step to the signed-in buyer's history. Never waits and never
/// fails where the buyer can see it: a lost step only makes "Lik inti" a
/// little less sharp.
void recordBrowse(
  Ref ref,
  BrowseKind kind, {
  String? query,
  String? itemId,
  String? liveId,
  String? sellerId,
  String? category,
  List<String> tags = const [],
}) {
  final me = ref.read(currentUserProvider).value?.id;
  if (me == null) return;
  unawaited(
    ref
        .read(browsingRepositoryProvider)
        .record(
          userId: me,
          kind: kind,
          query: query,
          itemId: itemId,
          liveId: liveId,
          sellerId: sellerId,
          category: category,
          tags: tags,
        )
        .catchError((Object _) => const Ok<void>(null)),
  );
}

/// [recordBrowse] from a widget.
void recordBrowseFrom(
  WidgetRef ref,
  BrowseKind kind, {
  String? itemId,
  String? liveId,
  String? sellerId,
}) {
  final me = ref.read(currentUserProvider).value?.id;
  if (me == null) return;
  unawaited(
    ref
        .read(browsingRepositoryProvider)
        .record(
          userId: me,
          kind: kind,
          itemId: itemId,
          liveId: liveId,
          sellerId: sellerId,
        )
        .catchError((Object _) => const Ok<void>(null)),
  );
}

/// A search the buyer ran from Lawwej or the Live tab's bar: its words, and
/// the category and tags it picked or names. Nothing when it searched
/// nothing.
void recordSearch(Ref ref, LiveFilter filter) {
  if (!hasSearch(filter)) return;
  final named = ref.read(labelIndexProvider).resolve(filter.query);
  final categories = {
    ?filter.category,
    for (final ids in named.values) ...ids.categories,
  };
  final tags = {...filter.tags, for (final ids in named.values) ...ids.tags};
  if (filter.query.trim().isEmpty && categories.isEmpty && tags.isEmpty) {
    return;
  }
  recordBrowse(
    ref,
    BrowseKind.search,
    query: filter.query.trim(),
    category: categories.firstOrNull,
    tags: tags.take(10).toList(),
  );
}
