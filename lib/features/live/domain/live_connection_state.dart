/// State of the connection to a live room. The live UI renders every case.
sealed class LiveConnectionState {
  const LiveConnectionState();
}

final class LiveIdle extends LiveConnectionState {
  const LiveIdle();
}

final class LiveConnecting extends LiveConnectionState {
  const LiveConnecting();
}

final class LiveOnAir extends LiveConnectionState {
  const LiveOnAir();
}

/// Network dropped; LiveKit is reconnecting. Keep the last frame on screen.
final class LiveReconnecting extends LiveConnectionState {
  const LiveReconnecting();
}

final class LiveEnded extends LiveConnectionState {
  const LiveEnded();
}

final class LiveFailed extends LiveConnectionState {
  const LiveFailed(this.reason);
  final String reason;
}
