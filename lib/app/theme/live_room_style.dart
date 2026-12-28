import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Tier 1 for the live room: the raw values, named by what they measure.
/// Only this file and `lib/app/theme.dart` hold colour literals.
abstract final class _Raw {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const live = Color(0xFFFE2C55);

  /// White at 70 %, 38 %, 24 % and 20 % opacity.
  static const white70 = Color(0xB3FFFFFF);
  static const white38 = Color(0x61FFFFFF);
  static const white24 = Color(0x3DFFFFFF);
  static const white20 = Color(0x33FFFFFF);

  /// Black at 85 %, 80 %, 62 %, 55 %, 40 %, 33 % and 0 % opacity.
  static const black85 = Color(0xD9000000);
  static const black80 = Color(0xCC000000);
  static const black55 = Color(0x8C000000);
  static const black40 = Color(0x66000000);
  static const black62 = Color(0x9E000000);
  static const black33 = Color(0x55000000);
  static const black00 = Color(0x00000000);
}

/// Tier 2: what the live room reads, named by role (design pass, owner,
/// 18 Dec 2026). Black and white over the video; the live red only marks
/// "live" and alerts. Every widget of the live room takes its colours,
/// shadows, corners, sizes and motion from here through [of].
@immutable
class LiveRoomStyle extends ThemeExtension<LiveRoomStyle> {
  const LiveRoomStyle({
    required this.text,
    required this.textMuted,
    required this.glass,
    required this.hairline,
    required this.actionFill,
    required this.onActionFill,
    required this.actionDisabledFill,
    required this.onActionDisabledFill,
    required this.sideFill,
    required this.onSideFill,
    required this.stateFill,
    required this.onStateFill,
    required this.accent,
    required this.dock,
    required this.panel,
    required this.chip,
    required this.backdrop,
    required this.scrimTop,
    required this.scrimBottom,
    required this.textShadow,
    required this.strongTextShadow,
    required this.buttonShadow,
    required this.raisedShadow,
    required this.cardRadius,
    required this.panelRadius,
    required this.railRadius,
    required this.dockRadius,
    required this.buttonRadius,
    required this.actionHeight,
    required this.actionGap,
    required this.actionLabel,
    required this.sideLabel,
    required this.stateLabel,
    required this.headline,
    required this.itemCode,
    required this.itemTitle,
    required this.itemPrice,
    required this.meta,
    required this.tiny,
    required this.giveawayTitle,
    required this.winnerBadge,
    required this.winnerName,
    required this.winnerPrice,
    required this.sellerName,
    required this.sellerMeta,
    required this.avatarLetter,
    required this.count,
    required this.railLabel,
    required this.initial,
    required this.chipLabel,
    required this.overlayIn,
    required this.tick,
  });

  /// The one look of the app (dark only, owner 16 Dec 2026).
  static const LiveRoomStyle dark = LiveRoomStyle(
    text: _Raw.white,
    textMuted: _Raw.white70,
    glass: _Raw.black40,
    hairline: _Raw.white24,
    actionFill: _Raw.white,
    onActionFill: _Raw.black,
    actionDisabledFill: _Raw.white38,
    onActionDisabledFill: _Raw.black55,
    sideFill: _Raw.white20,
    onSideFill: _Raw.white,
    stateFill: _Raw.black33,
    onStateFill: _Raw.white,
    accent: _Raw.live,
    dock: _Raw.black62,
    panel: _Raw.black80,
    chip: _Raw.white20,
    backdrop: _Raw.black,
    scrimTop: [_Raw.black55, _Raw.black00],
    scrimBottom: [_Raw.black00, _Raw.black85],
    textShadow: [Shadow(blurRadius: 4, color: _Raw.black55)],
    strongTextShadow: [Shadow(blurRadius: 8, color: _Raw.black85)],
    buttonShadow: [
      BoxShadow(blurRadius: 12, offset: Offset(0, 4), color: _Raw.black40),
    ],
    raisedShadow: [BoxShadow(blurRadius: 24, color: _Raw.black55)],
    cardRadius: 12,
    panelRadius: 14,
    railRadius: 24,
    dockRadius: 20,
    buttonRadius: 14,
    actionHeight: 48,
    actionGap: 10,
    actionLabel: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    sideLabel: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    stateLabel: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    headline: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    itemCode: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
    itemTitle: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    itemPrice: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
    meta: TextStyle(fontSize: 11.5),
    tiny: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
    giveawayTitle: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
    winnerBadge: TextStyle(fontSize: 64, fontWeight: FontWeight.w900),
    winnerName: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
    winnerPrice: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    sellerName: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    sellerMeta: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    avatarLetter: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    count: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    railLabel: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
    initial: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    chipLabel: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
    overlayIn: Duration(milliseconds: 250),
    tick: Duration(seconds: 1),
  );

  /// Text over the video, and its quieter second line.
  final Color text, textMuted;

  /// See-through dark fill of the boxes over the video.
  final Color glass;

  /// Thin separators over the video.
  final Color hairline;

  /// The main action (Buy, Mise): white fill, black label.
  final Color actionFill, onActionFill;
  final Color actionDisabledFill, onActionDisabledFill;

  /// The second action next to it (offer, Maximum).
  final Color sideFill, onSideFill;

  /// A state pill where nothing can be pressed (sold out, waiting).
  final Color stateFill, onStateFill;

  /// The live red: "live" and alerts only.
  final Color accent;

  /// The dark glass card that holds the product on show and its buttons,
  /// and the small tags inside it.
  final Color dock, chip;

  /// A bottom panel with lists to read: the video still shows behind it.
  final Color panel;

  /// Behind the video.
  final Color backdrop;

  /// Shade at the top and bottom of the video so the white text reads.
  final List<Color> scrimTop, scrimBottom;

  final List<Shadow> textShadow, strongTextShadow;
  final List<BoxShadow> buttonShadow, raisedShadow;

  final double cardRadius, panelRadius, railRadius, dockRadius, buttonRadius;

  /// Every button state in the action area has this height, so the layout
  /// never jumps when the seller changes the product or its selling type.
  final double actionHeight, actionGap;

  final TextStyle actionLabel, sideLabel, stateLabel, headline;
  final TextStyle itemCode, itemTitle, itemPrice, meta, tiny;
  final TextStyle giveawayTitle, winnerBadge, winnerName, winnerPrice;
  final TextStyle sellerName, sellerMeta, avatarLetter, count, railLabel;

  /// The first letter in a small round avatar.
  final TextStyle initial;

  /// The selling-type tag on the product.
  final TextStyle chipLabel;

  /// How long the winner takes to come in; one timer tick.
  final Duration overlayIn, tick;

  /// How long a winner stays big in the middle of the live.
  static const Duration winnerHold = Duration(seconds: 3);

  /// Reads the live room style. It is attached by [AppTheme.dark]; a missing
  /// one is a bug, never a silent fallback.
  static LiveRoomStyle of(BuildContext context) {
    final ext = Theme.of(context).extension<LiveRoomStyle>();
    assert(ext != null, 'LiveRoomStyle missing: build ThemeData via AppTheme.');
    return ext!;
  }

  /// [full], or nothing at all when the phone asks for no animations.
  static Duration motion(BuildContext context, Duration full) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : full;

  /// The main action button (white, big, rounded) with its drop shadow kept
  /// by the caller's [DecoratedBox]. [base] is the theme's button text, so
  /// the label keeps the app's font.
  ButtonStyle mainButton(TextStyle? base) => FilledButton.styleFrom(
    backgroundColor: actionFill,
    foregroundColor: onActionFill,
    disabledBackgroundColor: actionDisabledFill,
    disabledForegroundColor: onActionDisabledFill,
    minimumSize: Size.fromHeight(actionHeight),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: base?.merge(actionLabel) ?? actionLabel,
  );

  /// The second action next to the main one.
  ButtonStyle sideButton(TextStyle? base) => OutlinedButton.styleFrom(
    backgroundColor: sideFill,
    foregroundColor: onSideFill,
    disabledForegroundColor: textMuted,
    minimumSize: Size.fromHeight(actionHeight),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    side: BorderSide(color: hairline),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: base?.merge(sideLabel) ?? sideLabel,
  );

  @override
  LiveRoomStyle copyWith({
    Color? text,
    Color? textMuted,
    Color? glass,
    Color? hairline,
    Color? actionFill,
    Color? onActionFill,
    Color? actionDisabledFill,
    Color? onActionDisabledFill,
    Color? sideFill,
    Color? onSideFill,
    Color? stateFill,
    Color? onStateFill,
    Color? accent,
    Color? dock,
    Color? panel,
    Color? chip,
    Color? backdrop,
    List<Color>? scrimTop,
    List<Color>? scrimBottom,
    List<Shadow>? textShadow,
    List<Shadow>? strongTextShadow,
    List<BoxShadow>? buttonShadow,
    List<BoxShadow>? raisedShadow,
    double? cardRadius,
    double? panelRadius,
    double? railRadius,
    double? dockRadius,
    double? buttonRadius,
    double? actionHeight,
    double? actionGap,
    TextStyle? actionLabel,
    TextStyle? sideLabel,
    TextStyle? stateLabel,
    TextStyle? headline,
    TextStyle? itemCode,
    TextStyle? itemTitle,
    TextStyle? itemPrice,
    TextStyle? meta,
    TextStyle? tiny,
    TextStyle? giveawayTitle,
    TextStyle? winnerBadge,
    TextStyle? winnerName,
    TextStyle? winnerPrice,
    TextStyle? sellerName,
    TextStyle? sellerMeta,
    TextStyle? avatarLetter,
    TextStyle? count,
    TextStyle? railLabel,
    TextStyle? initial,
    TextStyle? chipLabel,
    Duration? overlayIn,
    Duration? tick,
  }) => LiveRoomStyle(
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    glass: glass ?? this.glass,
    hairline: hairline ?? this.hairline,
    actionFill: actionFill ?? this.actionFill,
    onActionFill: onActionFill ?? this.onActionFill,
    actionDisabledFill: actionDisabledFill ?? this.actionDisabledFill,
    onActionDisabledFill: onActionDisabledFill ?? this.onActionDisabledFill,
    sideFill: sideFill ?? this.sideFill,
    onSideFill: onSideFill ?? this.onSideFill,
    stateFill: stateFill ?? this.stateFill,
    onStateFill: onStateFill ?? this.onStateFill,
    accent: accent ?? this.accent,
    dock: dock ?? this.dock,
    panel: panel ?? this.panel,
    chip: chip ?? this.chip,
    backdrop: backdrop ?? this.backdrop,
    scrimTop: scrimTop ?? this.scrimTop,
    scrimBottom: scrimBottom ?? this.scrimBottom,
    textShadow: textShadow ?? this.textShadow,
    strongTextShadow: strongTextShadow ?? this.strongTextShadow,
    buttonShadow: buttonShadow ?? this.buttonShadow,
    raisedShadow: raisedShadow ?? this.raisedShadow,
    cardRadius: cardRadius ?? this.cardRadius,
    panelRadius: panelRadius ?? this.panelRadius,
    railRadius: railRadius ?? this.railRadius,
    dockRadius: dockRadius ?? this.dockRadius,
    buttonRadius: buttonRadius ?? this.buttonRadius,
    actionHeight: actionHeight ?? this.actionHeight,
    actionGap: actionGap ?? this.actionGap,
    actionLabel: actionLabel ?? this.actionLabel,
    sideLabel: sideLabel ?? this.sideLabel,
    stateLabel: stateLabel ?? this.stateLabel,
    headline: headline ?? this.headline,
    itemCode: itemCode ?? this.itemCode,
    itemTitle: itemTitle ?? this.itemTitle,
    itemPrice: itemPrice ?? this.itemPrice,
    meta: meta ?? this.meta,
    tiny: tiny ?? this.tiny,
    giveawayTitle: giveawayTitle ?? this.giveawayTitle,
    winnerBadge: winnerBadge ?? this.winnerBadge,
    winnerName: winnerName ?? this.winnerName,
    winnerPrice: winnerPrice ?? this.winnerPrice,
    sellerName: sellerName ?? this.sellerName,
    sellerMeta: sellerMeta ?? this.sellerMeta,
    avatarLetter: avatarLetter ?? this.avatarLetter,
    count: count ?? this.count,
    railLabel: railLabel ?? this.railLabel,
    initial: initial ?? this.initial,
    chipLabel: chipLabel ?? this.chipLabel,
    overlayIn: overlayIn ?? this.overlayIn,
    tick: tick ?? this.tick,
  );

  @override
  LiveRoomStyle lerp(LiveRoomStyle? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    double d(double a, double b) => lerpDouble(a, b, t)!;
    TextStyle s(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    List<Color> cs(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length && i < b.length; i++) c(a[i], b[i]),
    ];
    return LiveRoomStyle(
      text: c(text, other.text),
      textMuted: c(textMuted, other.textMuted),
      glass: c(glass, other.glass),
      hairline: c(hairline, other.hairline),
      actionFill: c(actionFill, other.actionFill),
      onActionFill: c(onActionFill, other.onActionFill),
      actionDisabledFill: c(actionDisabledFill, other.actionDisabledFill),
      onActionDisabledFill: c(onActionDisabledFill, other.onActionDisabledFill),
      sideFill: c(sideFill, other.sideFill),
      onSideFill: c(onSideFill, other.onSideFill),
      stateFill: c(stateFill, other.stateFill),
      onStateFill: c(onStateFill, other.onStateFill),
      accent: c(accent, other.accent),
      dock: c(dock, other.dock),
      panel: c(panel, other.panel),
      chip: c(chip, other.chip),
      backdrop: c(backdrop, other.backdrop),
      scrimTop: cs(scrimTop, other.scrimTop),
      scrimBottom: cs(scrimBottom, other.scrimBottom),
      textShadow: Shadow.lerpList(textShadow, other.textShadow, t)!,
      strongTextShadow: Shadow.lerpList(
        strongTextShadow,
        other.strongTextShadow,
        t,
      )!,
      buttonShadow: BoxShadow.lerpList(buttonShadow, other.buttonShadow, t)!,
      raisedShadow: BoxShadow.lerpList(raisedShadow, other.raisedShadow, t)!,
      cardRadius: d(cardRadius, other.cardRadius),
      panelRadius: d(panelRadius, other.panelRadius),
      railRadius: d(railRadius, other.railRadius),
      dockRadius: d(dockRadius, other.dockRadius),
      buttonRadius: d(buttonRadius, other.buttonRadius),
      actionHeight: d(actionHeight, other.actionHeight),
      actionGap: d(actionGap, other.actionGap),
      actionLabel: s(actionLabel, other.actionLabel),
      sideLabel: s(sideLabel, other.sideLabel),
      stateLabel: s(stateLabel, other.stateLabel),
      headline: s(headline, other.headline),
      itemCode: s(itemCode, other.itemCode),
      itemTitle: s(itemTitle, other.itemTitle),
      itemPrice: s(itemPrice, other.itemPrice),
      meta: s(meta, other.meta),
      tiny: s(tiny, other.tiny),
      giveawayTitle: s(giveawayTitle, other.giveawayTitle),
      winnerBadge: s(winnerBadge, other.winnerBadge),
      winnerName: s(winnerName, other.winnerName),
      winnerPrice: s(winnerPrice, other.winnerPrice),
      sellerName: s(sellerName, other.sellerName),
      sellerMeta: s(sellerMeta, other.sellerMeta),
      avatarLetter: s(avatarLetter, other.avatarLetter),
      count: s(count, other.count),
      railLabel: s(railLabel, other.railLabel),
      initial: s(initial, other.initial),
      chipLabel: s(chipLabel, other.chipLabel),
      // Durations do not blend: snap halfway.
      overlayIn: t < 0.5 ? overlayIn : other.overlayIn,
      tick: t < 0.5 ? tick : other.tick,
    );
  }
}
