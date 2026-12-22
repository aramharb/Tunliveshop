import 'package:souk_live/features/voice/domain/voice_command.dart';

/// One phrase of the recognition test: what the speaker reads and what the
/// app must understand.
class VoiceTestPhrase {
  const VoiceTestPhrase(
    this.number,
    this.expected, {
    this.quantityFirst = false,
  });

  /// 1 to 20.
  final int number;
  final VoiceCommand expected;

  /// The quantity is said before the price.
  final bool quantityFirst;

  /// "annuler" counts only while a card is showing, so its phrases are tested
  /// in that situation.
  bool get cardShowing => expected is CancelVoiceCommand;
}

/// The fixed list of ADR 0019: 12 full commands, 3 with one value left out,
/// 3 "suivant" and 2 "annuler". Do not change it once the counted test has
/// started: every speaker reads the same list.
const List<VoiceTestPhrase> voiceTestPhrases = [
  VoiceTestPhrase(
    1,
    VoiceCommand.product(code: 25, priceMillimes: 15000, quantity: 3),
  ),
  VoiceTestPhrase(
    2,
    VoiceCommand.product(code: 7, priceMillimes: 8500, quantity: 1),
  ),
  VoiceTestPhrase(
    3,
    VoiceCommand.product(code: 71, priceMillimes: 45000, quantity: 12),
  ),
  VoiceTestPhrase(
    4,
    VoiceCommand.product(code: 120, priceMillimes: 95000, quantity: 2),
  ),
  VoiceTestPhrase(
    5,
    VoiceCommand.product(code: 3, priceMillimes: 12900, quantity: 10),
  ),
  VoiceTestPhrase(
    6,
    VoiceCommand.product(code: 80, priceMillimes: 35000, quantity: 5),
  ),
  VoiceTestPhrase(7, VoiceCommand.next()),
  VoiceTestPhrase(
    8,
    VoiceCommand.product(code: 214, priceMillimes: 60000, quantity: 4),
  ),
  VoiceTestPhrase(
    9,
    VoiceCommand.product(code: 16, priceMillimes: 22750, quantity: 20),
  ),
  VoiceTestPhrase(10, VoiceCommand.cancel()),
  VoiceTestPhrase(
    11,
    VoiceCommand.product(code: 95, priceMillimes: 120000, quantity: 1),
  ),
  VoiceTestPhrase(12, VoiceCommand.product(code: 33, priceMillimes: 28000)),
  VoiceTestPhrase(
    13,
    VoiceCommand.product(code: 308, priceMillimes: 18000, quantity: 50),
  ),
  VoiceTestPhrase(14, VoiceCommand.next()),
  VoiceTestPhrase(
    15,
    VoiceCommand.product(code: 42, priceMillimes: 75000, quantity: 6),
    quantityFirst: true,
  ),
  VoiceTestPhrase(16, VoiceCommand.product(code: 110, quantity: 15)),
  VoiceTestPhrase(
    17,
    VoiceCommand.product(code: 91, priceMillimes: 5200, quantity: 30),
  ),
  VoiceTestPhrase(18, VoiceCommand.cancel()),
  VoiceTestPhrase(19, VoiceCommand.product(code: 64, priceMillimes: 49000)),
  VoiceTestPhrase(20, VoiceCommand.next()),
];
