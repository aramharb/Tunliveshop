import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/features/live_requests/domain/request_queue.dart';
import 'package:souk_live/features/seller_items/domain/item_check.dart';

LiveRequest _req(String id, LiveRequestStatus status, int second) =>
    LiveRequest(
      id: id,
      liveId: 'live1',
      buyerId: 'b1',
      itemId: 'i1',
      status: status,
      createdAt: DateTime.utc(2026, 1, 1, 0, 0, second),
    );

void main() {
  test('merging the same request twice does not duplicate it', () {
    final a = _req('a', LiveRequestStatus.pending, 1);
    final merged = mergeRequests(
      [a],
      [a, _req('b', LiveRequestStatus.pending, 2)],
    );
    expect(merged.map((r) => r.id), ['a', 'b']);
  });

  test('server copy replaces local copy and held requests are kept', () {
    final local = _req('a', LiveRequestStatus.pending, 1);
    final fromServer = local.copyWith(status: LiveRequestStatus.held);
    final merged = mergeRequests([local], [fromServer]);
    expect(heldRequests(merged).single.id, 'a');
  });

  test('go live needs at least one fully checked item', () {
    const partial = ItemCheck(itemId: 'i1', liveId: 'l1', photoOk: true);
    const full = ItemCheck(
      itemId: 'i2',
      liveId: 'l1',
      photoOk: true,
      priceOk: true,
      sizeOk: true,
      conditionOk: true,
      stockOk: true,
    );
    expect(canGoLive([partial]), isFalse);
    expect(canGoLive([partial, full]), isTrue);
    expect(canPin('i1', [partial, full]), isFalse);
  });
}
