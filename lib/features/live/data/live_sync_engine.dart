import 'dart:async';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_sync.dart';

/// Reads the whole state of a live from the server (`live_snapshot()`).
abstract interface class LiveSnapshotSource {
  Future<LiveState> fetch(String liveId);
}

/// Keeps one live's state in step (scope 4.2): a snapshot first, then the
/// data channel's events. When the connection drops, the state is marked
/// stale; when it comes back, a new snapshot replaces it and the events
/// that arrived meanwhile are applied on top, so nothing missed stays
/// missing.
class LiveSync {
  LiveSync({required this.liveId, required this._source});

  final String liveId;
  final LiveSnapshotSource _source;

  /// Events kept while a snapshot is on its way; older ones are dropped.
  static const int maxBuffered = 500;

  final StreamController<LiveState> _states =
      StreamController<LiveState>.broadcast();
  final List<LiveEvent> _buffer = [];
  LiveState? _state;
  bool _fetching = false;
  bool _fetchAgain = false;
  bool _dropped = false;

  Stream<LiveState> get states => _states.stream;
  LiveState? get current => _state;

  void _emit() {
    if (_state case final s? when !_states.isClosed) _states.add(s);
  }

  /// Takes a new snapshot. Calls made while one is on its way ask for one
  /// more after it, so the last call always wins.
  Future<void> resync() async {
    if (_fetching) {
      _fetchAgain = true;
      return;
    }
    _fetching = true;
    if (_state case final s?) {
      _state = s.copyWith(stale: true);
      _emit();
    }
    try {
      do {
        _fetchAgain = false;
        var next = await _source.fetch(liveId);
        for (final e in _buffer) {
          next = applyLiveEvent(next, e);
        }
        _buffer.clear();
        _state = next.copyWith(stale: _dropped);
      } while (_fetchAgain);
    } on Object catch (error) {
      // Stays stale; the next reconnect or call tries again.
      appLogger.w('Live snapshot failed', error: error);
    } finally {
      _fetching = false;
      _emit();
    }
  }

  void onEvent(LiveEvent e) {
    final s = _state;
    if (_fetching || s == null) {
      _buffer.add(e);
      if (_buffer.length > maxBuffered) _buffer.removeAt(0);
      return;
    }
    _state = applyLiveEvent(s, e);
    _emit();
  }

  void onConnection(LiveConnectionState c) {
    switch (c) {
      case LiveReconnecting() || LiveFailed():
        _dropped = true;
        if (_state case final s? when !s.stale) {
          _state = s.copyWith(stale: true);
          _emit();
        }
      case LiveOnAir():
        if (_dropped) {
          _dropped = false;
          unawaited(resync());
        }
      case LiveIdle() || LiveConnecting() || LiveEnded():
        break;
    }
  }

  Future<void> dispose() => _states.close();
}
