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

  /// No face found for a moment: the whole picture is blurred.
  blurred,

  /// The seller said no face is in the picture, and none is found.
  noFace,

  /// The mask broke: the picture is black, never the real face.
  failed;

  /// Reads the native side's word. An unknown one counts as [failed].
  static FaceMaskState fromWire(Object? value) => switch (value) {
    'off' => off,
    'masked' => masked,
    'blurred' => blurred,
    'noFace' => noFace,
    _ => failed,
  };
}
