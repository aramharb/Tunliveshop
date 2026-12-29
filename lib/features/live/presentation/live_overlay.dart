import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/live_room_style.dart';

/// The parts the seller's and the buyer's live rooms share (owner, 29 Dec
/// 2026: the buyer's room looks like the seller's): the video fills the whole
/// screen and these float over it.

/// The cards, chips, sheets and messages of a live, see-through over the
/// video. Sheets opened from here take it with them. Messages float
/// [snackBottom] above the bottom, clear of the comment box and the product.
ThemeData liveOverVideoTheme(
  ThemeData theme,
  LiveRoomStyle st, {
  double snackBottom = 140,
}) => theme.copyWith(
  // Chips paint this under their own colour.
  canvasColor: Colors.transparent,
  colorScheme: theme.colorScheme.copyWith(tertiaryContainer: st.dock),
  cardTheme: theme.cardTheme.copyWith(color: st.dock),
  chipTheme: theme.chipTheme.copyWith(backgroundColor: st.dock),
  bottomSheetTheme: theme.bottomSheetTheme.copyWith(
    backgroundColor: st.panel,
    modalBackgroundColor: st.panel,
  ),
  snackBarTheme: theme.snackBarTheme.copyWith(
    behavior: SnackBarBehavior.floating,
    insetPadding: EdgeInsets.fromLTRB(16, 0, 16, snackBottom),
  ),
);

/// Darkens the top and the bottom of the video so the white text reads.
class LiveShade extends StatelessWidget {
  const LiveShade({super.key});

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.18, 0.5, 1],
            colors: [...st.scrimTop, ...st.scrimBottom],
          ),
        ),
      ),
    );
  }
}

/// Low chips (viewers, timer, connection) under the top bar, so the video
/// stays clear.
class LiveLowChips extends StatelessWidget {
  const LiveLowChips({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final st = LiveRoomStyle.of(context);
    return Theme(
      data: theme.copyWith(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        chipTheme: theme.chipTheme.copyWith(
          labelStyle: theme.chipTheme.labelStyle?.merge(st.meta),
          labelPadding: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(4),
        ),
      ),
      child: child,
    );
  }
}

/// The live's title in a dark pill, in the top bar.
class LiveTitlePill extends StatelessWidget {
  const LiveTitlePill({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ShapeDecoration(color: st.dock, shape: const StadiumBorder()),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: st.headline.copyWith(color: st.text),
      ),
    );
  }
}

/// One labelled box of the side column (shop, lists, my order, share).
class LiveRailButton extends StatelessWidget {
  const LiveRailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.tooltip,
    super.key,
  });

  /// Takes the room's text colour and a 22 size unless it sets its own.
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  /// Shown on the icon when not null.
  final String? badge;

  /// Shown on a long press, and read by screen readers in place of
  /// [label], when set.
  final String? tooltip;

  /// Width of the side column the buttons sit in.
  static const double railWidth = 68;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    final said = tooltip ?? (badge == null ? label : '$label ($badge)');
    final button = Semantics(
      button: true,
      label: said,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
        child: Material(
          color: st.dock,
          borderRadius: BorderRadius.circular(st.cardRadius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(st.cardRadius),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                children: [
                  Badge(
                    isLabelVisible: badge != null,
                    label: Text(badge ?? ''),
                    child: IconTheme.merge(
                      data: IconThemeData(color: st.text, size: 22),
                      child: icon,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: st.railLabel.copyWith(
                        color: st.text,
                        shadows: st.textShadow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// The tall see-through box of round buttons at the end of the side column
/// (the seller's mic and camera, the buyer's sound and settings).
class LiveControlsPill extends StatelessWidget {
  const LiveControlsPill({required this.children, super.key});

  final List<Widget> children;

  /// Size of each round button in it.
  static const double buttonSize = 44;

  /// The look of a button in it; [selected] for a state that is not the
  /// usual one (mic off, sound off).
  static ButtonStyle buttonStyle(LiveRoomStyle st, {bool selected = false}) {
    final style = IconButton.styleFrom(
      foregroundColor: st.text,
      disabledForegroundColor: st.textMuted,
      fixedSize: const Size.square(buttonSize),
      minimumSize: const Size.square(buttonSize),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return selected
        ? style.copyWith(
            backgroundColor: WidgetStatePropertyAll(st.actionFill),
            foregroundColor: WidgetStatePropertyAll(st.onActionFill),
          )
        : style;
  }

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: st.dock,
        borderRadius: BorderRadius.circular(st.railRadius),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
