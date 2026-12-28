import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/data/product_feed_repository.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';

/// Records every query, and fails while [offline].
class RecordingFeed implements ProductFeedRepository {
  RecordingFeed(FakeBackend db) : _inner = FakeProductFeedRepository(db);

  final FakeProductFeedRepository _inner;
  final List<(ProductFeedFilter, ProductFeedCursor?)> queries = [];
  bool offline = false;

  @override
  Future<Result<ProductFeedPage>> load(
    ProductFeedFilter filter, {
    ProductFeedCursor? after,
  }) async {
    queries.add((filter, after));
    if (offline) return const Err(NetworkFailure());
    return _inner.load(filter, after: after);
  }
}
