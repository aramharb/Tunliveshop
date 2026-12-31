import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// A short label on a ticket: a state such as "Wfa", or a warning in red.
class TicketFlag {
  const TicketFlag(this.text, {this.alert = false, this.key});

  final String text;

  /// Low stock, sold out: in the live colour.
  final bool alert;
  final Key? key;
}

/// One product as a ticket (owner, 29 Dec 2026): the seller's stock and the
/// buyer's shop page show every product in the same container. The top holds
/// the photo, the code, the name, the price and the details; under a torn
/// line, [footer] holds what the reader can do or count.
class ProductTicket extends StatelessWidget {
  const ProductTicket({
    required this.photo,
    required this.code,
    required this.title,
    required this.price,
    required this.footer,
    this.priceNote,
    this.flags = const [],
    this.details = const [],
    this.description,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(
      horizontal: AppSpacing.page,
      vertical: 6,
    ),
    super.key,
  });

  /// The photo, built for a square of the given side.
  final Widget Function(double side) photo;

  /// Shown as `#001`; null when the reader has no code (never cut short).
  final int? code;
  final String title;
  final String price;

  /// A word before the price: "Soum fixe", "Soum el loul"...
  final String? priceNote;
  final List<TicketFlag> flags;

  /// Size, colour, condition, category...
  final List<String> details;
  final String? description;
  final Widget footer;
  final VoidCallback? onTap;

  /// Around the ticket: the page's side margins, unless it sits in a row.
  final EdgeInsetsGeometry margin;

  static const double _radius = 16;
  static const double _inner = 12;
  static const double _maxPhoto = 104;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final description = this.description;
    return Padding(
      padding: margin,
      child: Material(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(_radius),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(_inner),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = min(_maxPhoto, constraints.maxWidth * 0.3);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(_inner),
                          child: SizedBox.square(
                            dimension: side,
                            child: photo(side),
                          ),
                        ),
                        const SizedBox(width: _inner),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              if (code != null || flags.isNotEmpty)
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (code case final code?)
                                      _Pill(
                                        key: const Key('ticketCode'),
                                        text: formatProductCode(code),
                                        ltr: true,
                                      ),
                                    for (final flag in flags)
                                      _Pill(
                                        key: flag.key,
                                        text: flag.text,
                                        alert: flag.alert,
                                      ),
                                  ],
                                ),
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium,
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    if (priceNote case final note?)
                                      TextSpan(
                                        text: '$note  ',
                                        style: const TextStyle(
                                          color: AppTheme.muted,
                                        ),
                                      ),
                                    TextSpan(
                                      text: price,
                                      style: text.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                              if (details.isNotEmpty)
                                Text(
                                  details.join(' · '),
                                  style: text.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              if (description != null)
                                Text(
                                  description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall?.copyWith(
                                    color: AppTheme.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const _Tear(),
            Padding(
              padding: const EdgeInsets.fromLTRB(_inner, 0, _inner, 8),
              child: footer,
            ),
          ],
        ),
      ),
    );
  }
}

/// The code, or a short state, in a small box that never wraps.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    this.alert = false,
    this.ltr = false,
    super.key,
  });

  final String text;
  final bool alert;

  /// A code reads left to right in every language.
  final bool ltr;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: alert ? AppTheme.live : AppTheme.surface3,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        textDirection: ltr ? TextDirection.ltr : null,
        style: const TextStyle(
          color: AppTheme.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// The torn line of a ticket: a notch on each side and a dashed line.
class _Tear extends StatelessWidget {
  const _Tear();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 20,
    child: CustomPaint(
      painter: _TearPainter(Theme.of(context).scaffoldBackgroundColor),
    ),
  );
}

class _TearPainter extends CustomPainter {
  const _TearPainter(this.background);

  final Color background;

  static const double _notch = 10;
  static const double _dash = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final hole = Paint()..color = background;
    canvas
      ..drawCircle(Offset(0, y), _notch, hole)
      ..drawCircle(Offset(size.width, y), _notch, hole);
    final line = Paint()
      ..color = AppTheme.surface3
      ..strokeWidth = 1.5;
    for (var x = _notch + 6; x < size.width - _notch - 6; x += _dash * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset(min(x + _dash, size.width - _notch - 6), y),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_TearPainter old) => old.background != background;
}
