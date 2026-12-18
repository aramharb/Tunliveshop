/// Account safety (owner, 18 Dec 2026): the person reports their account as
/// hacked, and everything that can move money or goods stops until the
/// owner checks it by hand.
///
/// Recovering the account itself stays with Google: FripiLive has no
/// password of its own, so a forgotten, hacked or lost account comes back
/// through Google's own checks, then a new sign-in.
library;

/// `account_freezes.status`.
enum FreezeStatus {
  /// Reported as hacked; waiting for the owner's check.
  frozen,

  /// The owner checked it and lifted the freeze.
  released,
}

/// One person's hacked-account report and the owner's answer.
class AccountFreeze {
  /// A report, frozen or released.
  const AccountFreeze({
    required this.userId,
    required this.status,
    required this.reportedAt,
    this.note,
    this.reviewedAt,
  });

  /// The account that was reported.
  final String userId;

  /// Frozen until the owner releases it.
  final FreezeStatus status;

  /// What the person wrote, if anything (at most [maxHackNoteLength]).
  final String? note;

  /// When the person reported it.
  final DateTime reportedAt;

  /// When the owner lifted the freeze.
  final DateTime? reviewedAt;

  /// True while the shop, lives and open orders are stopped.
  bool get isFrozen => status == FreezeStatus.frozen;
}

/// The longest note a hacked-account report keeps.
const int maxHackNoteLength = 500;

/// A note is optional; when given it fits in [maxHackNoteLength].
bool isValidHackNote(String note) => note.trim().length <= maxHackNoteLength;
