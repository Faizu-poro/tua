import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/tua_theme.dart';

const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const List<String> monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// "Tue 23 Dec" (adds the year when it is not the current year).
String fmtDate(DateTime d) {
  final base = '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
  return d.year == DateTime.now().year ? base : '$base ${d.year}';
}

/// "23 Dec"
String fmtShort(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// A small rounded label.
class TuaPill extends StatelessWidget {
  const TuaPill(this.text, {super.key, this.color, this.textColor});
  final String text;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor ?? TuaColors.ink),
      ),
    );
  }
}

/// A bold small heading used inside cards.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.muted),
      ),
    );
  }
}

/// A bulleted list of short lines.
class Bullets extends StatelessWidget {
  const Bullets(this.items, {super.key});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(t)),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

const Color _estrogenColor = Color(0xFFE5779A);
const Color _progesteroneColor = Color(0xFF8E6FD1);
const Color _lhColor = Color(0xFFF2A33A);
const Color _fshColor = Color(0xFF4BA3A0);

double _g(double x, double mu, double sigma) {
  final z = (x - mu) / sigma;
  return math.exp(-0.5 * z * z);
}

double _smooth(double x, double a, double b) {
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

// Relative (not exact) hormone shapes for a typical 28-day cycle, 0 to 1.
double _estrogen(double x) => ((0.12 + 0.88 * _g(x, 13, 2.6) + 0.45 * _g(x, 21, 3.4)) / 1.05).clamp(0.0, 1.0);
double _progesterone(double x) => 0.04 + 0.96 * _g(x, 21, 3.8) * _smooth(x, 12, 16);
double _lh(double x) => 0.1 + 0.9 * _g(x, 14, 0.9);
double _fsh(double x) => 0.12 + 0.28 * _g(x, 3, 3.2) + 0.38 * _g(x, 14, 1.1);

/// Relative hormone curves across a typical 28-day cycle.
class HormoneChart extends StatelessWidget {
  const HormoneChart({super.key, this.highlightDay});

  /// Day (1 to 28) of the typical cycle to mark with a vertical line.
  final int? highlightDay;

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 190,
          width: double.infinity,
          child: CustomPaint(
            painter: _HormonePainter(textColor: textColor, highlightDay: highlightDay),
          ),
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            _LegendDot(_estrogenColor, 'Estrogen'),
            _LegendDot(_progesteroneColor, 'Progesterone'),
            _LegendDot(_lhColor, 'LH'),
            _LegendDot(_fshColor, 'FSH'),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Shapes show how each hormone rises and falls in a typical 28-day cycle (relative levels, not exact numbers). '
          'Your own pattern will differ.',
          style: TextStyle(fontSize: 11, color: TuaColors.muted),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _HormonePainter extends CustomPainter {
  _HormonePainter({required this.textColor, this.highlightDay});
  final Color textColor;
  final int? highlightDay;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 4.0;
    const bottomPad = 34.0;
    final w = size.width - leftPad;
    final h = size.height - bottomPad;

    double xFor(double day) => leftPad + (day - 1) / 27 * w;
    double yFor(double v) => h - v * (h - 8);

    // Phase bands (typical 28-day cycle).
    void band(double fromDay, double toDay, Color c, String label) {
      final rect = Rect.fromLTRB(xFor(fromDay), 0, xFor(toDay), h);
      canvas.drawRect(rect, Paint()..color = c.withValues(alpha: 0.28));
      final tp = TextPainter(
        text: TextSpan(text: label, style: TextStyle(fontSize: 9.5, color: textColor.withValues(alpha: 0.7))),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width);
      tp.paint(canvas, Offset(rect.left + (rect.width - tp.width) / 2, h + 20));
    }

    band(1, 5.5, TuaColors.blush, 'Period');
    band(5.5, 12.5, TuaColors.sage, 'Follicular');
    band(12.5, 15.5, TuaColors.butter, 'Ovulation');
    band(15.5, 28, TuaColors.lavender, 'Luteal');

    // Baseline.
    canvas.drawLine(
      Offset(leftPad, h),
      Offset(size.width, h),
      Paint()
        ..color = textColor.withValues(alpha: 0.25)
        ..strokeWidth = 1,
    );

    // Day labels.
    for (final day in [1, 7, 14, 21, 28]) {
      final tp = TextPainter(
        text: TextSpan(text: '$day', style: TextStyle(fontSize: 10, color: textColor.withValues(alpha: 0.7))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(xFor(day.toDouble()) - tp.width / 2, h + 4));
    }

    void curve(double Function(double) f, Color color) {
      final path = Path();
      for (var i = 0; i <= 108; i++) {
        final day = 1 + i / 4;
        final p = Offset(xFor(day), yFor(f(day)));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round,
      );
    }

    curve(_fsh, _fshColor);
    curve(_lh, _lhColor);
    curve(_progesterone, _progesteroneColor);
    curve(_estrogen, _estrogenColor);

    final hd = highlightDay;
    if (hd != null && hd >= 1 && hd <= 28) {
      final x = xFor(hd.toDouble());
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, h),
        Paint()
          ..color = textColor.withValues(alpha: 0.8)
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(Offset(x, 6), 4, Paint()..color = textColor);
    }
  }

  @override
  bool shouldRepaint(covariant _HormonePainter old) =>
      old.highlightDay != highlightDay || old.textColor != textColor;
}
