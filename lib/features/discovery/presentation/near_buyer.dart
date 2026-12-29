import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/profile/presentation/profile_providers.dart';

/// Opens a list on the governorate of the buyer's default address (scope 14),
/// for Accueil, Live and Lawwej.
///
/// - Without an address the list opens on every governorate.
/// - It follows the address while the buyer has not chosen a governorate, or
///   all of them, on that screen. Their choice then stays.
/// - When nothing at all is found there, the list widens to every
///   governorate instead of showing an empty page the buyer never asked for.
///   The next search or category starts near the buyer again.
mixin NearBuyer<S> on AnyNotifier<S, S> {
  static const Duration _addressWait = Duration(seconds: 2);

  bool _chosen = false;
  bool _started = false;
  Governorate? _byDefault;

  /// Puts [governorate] in the filter, without loading.
  void putGovernorate(Governorate? governorate);

  Governorate? get shownGovernorate;

  /// Loads the first page with the filter as it is.
  Future<void> reload();

  /// The buyer picked a governorate, or all of them.
  void governorateChosen() => _chosen = true;

  /// Whether the governorate in the filter was put there by the app.
  bool get isDefaultGovernorate =>
      !_chosen && _byDefault != null && shownGovernorate == _byDefault;

  /// For `build`: the first load, on the buyer's governorate.
  void startNearBuyer() {
    ref.listen(buyerGovernorateProvider, (_, home) {
      if (!_started || _chosen || home == _byDefault) return;
      _byDefault = home;
      putGovernorate(home);
      unawaited(reload());
    });
    unawaited(Future.microtask(_start));
  }

  Future<void> _start() async {
    if (!ref.mounted) return;
    // A slow address does not hold the list back: it is followed later.
    try {
      await _address().timeout(_addressWait);
    } on Object {
      // No address known: every governorate.
    }
    if (!ref.mounted) return;
    // Read before [_started]: the read itself can wake the listener above.
    final home = ref.read(buyerGovernorateProvider);
    _started = true;
    if (!_chosen) {
      _byDefault = home;
      putGovernorate(_byDefault);
    }
    await reload();
  }

  Future<void> _address() async {
    // Signed-in first: the addresses are empty until the buyer is known.
    await ref.read(currentUserProvider.future);
    if (ref.mounted) await ref.read(myAddressesProvider.future);
  }

  /// The governorate a new search or category starts on, when [asked] is the
  /// one in its filter.
  Governorate? startingGovernorate(Governorate? asked) =>
      _chosen || !_started ? asked : asked ?? _byDefault;

  /// After a first page with nothing in it: true when the filter was widened
  /// and has to be loaded again.
  bool widenDefault() {
    if (!isDefaultGovernorate) return false;
    putGovernorate(null);
    return true;
  }
}
