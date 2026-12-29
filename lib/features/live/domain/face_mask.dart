/// What the seller's picture looks like while the face mask is used
/// (scope 18.4). Every value but [starting] comes from the phone's native
/// side.
enum FaceMaskState {
  /// The camera picture as it is.
  off,

  /// Turned on, no masked picture seen yet.
  starting,

  /// Every face found is covered.
  masked,

  /// Nobody found: only faces are covered, so the picture shows as it is
  /// (owner, 29 Dec 2026).
  noFace,

  /// The mask stopped: the picture stays on the last masked one, or black,
  /// never the real face.
  failed;

  /// Reads the native side's word. An unknown one counts as [failed].
  static FaceMaskState fromWire(Object? value) => switch (value) {
    'off' => off,
    'masked' => masked,
    'noFace' => noFace,
    _ => failed,
  };
}
