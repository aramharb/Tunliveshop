/// What the live room shows of a giveaway (scope 2.11): the "watch to win"
/// timer card on the left and the giveaway card on the right.
///
/// Giveaways themselves are not built: their rules wait on the owner's legal
/// check (backlog P3-08). Until then no live has one, so both slots stay
/// empty; only the layout keeps their place.
typedef GiveawayTeaser = ({
  String title,
  int entries,
  DateTime endsAt,

  /// Viewers enter by watching until [endsAt] ("Etfarej w erba7").
  bool watchToWin,
});
