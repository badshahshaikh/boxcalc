import 'package:flutter/material.dart';

/// Vector illustrations drawn locally. The reference HTML was used for look
/// and feel only; nothing from its script is reused here.
enum IllustrationKind {
  universal,
  lockBottom,
  paper,
  sheet,
  boxBrown,
  boxWhite,
  boxRed,
  mono,
  ply3,
  ply5,
  ply7,
  shapeRsc,
  shapeTray,
  shapeFlat,
}

class BoxIllustration extends StatelessWidget {
  final IllustrationKind kind;
  final double width;
  final double height;

  const BoxIllustration(
    this.kind, {
    super.key,
    this.width = 120,
    this.height = 64,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _IllustrationPainter(kind)),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  final IllustrationKind kind;

  const _IllustrationPainter(this.kind);

  @override
  void paint(Canvas canvas, Size size) {
    switch (kind) {
      case IllustrationKind.universal:
      case IllustrationKind.shapeRsc:
        _drawBox(canvas, size, brownShades);
      case IllustrationKind.lockBottom:
        _drawLockBottom(canvas, size);
      case IllustrationKind.paper:
        _drawPaperRoll(canvas, size);
      case IllustrationKind.sheet:
        _drawSheets(canvas, size);
      case IllustrationKind.boxBrown:
        _drawBox(canvas, size, brownShades);
      case IllustrationKind.boxWhite:
        _drawBox(canvas, size, whiteShades);
      case IllustrationKind.boxRed:
        _drawBox(canvas, size, redShades);
      case IllustrationKind.mono:
        _drawPly(canvas, size, 1);
      case IllustrationKind.ply3:
        _drawPly(canvas, size, 3);
      case IllustrationKind.ply5:
        _drawPly(canvas, size, 5);
      case IllustrationKind.ply7:
        _drawPly(canvas, size, 7);
      case IllustrationKind.shapeTray:
        _drawTray(canvas, size);
      case IllustrationKind.shapeFlat:
        _drawFlat(canvas, size);
    }
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind;

  static const brownShades = [
    Color(0xFFDFAE6F),
    Color(0xFFB9854F),
    Color(0xFF9A6A3A),
  ];
  static const whiteShades = [
    Color(0xFFFBF9F5),
    Color(0xFFE3DED5),
    Color(0xFFC8C1B5),
  ];
  static const redShades = [
    Color(0xFFE8705A),
    Color(0xFFC8452F),
    Color(0xFFA23323),
  ];
}

final brownShades = _IllustrationPainter.brownShades;
final whiteShades = _IllustrationPainter.whiteShades;
final redShades = _IllustrationPainter.redShades;

void _polygon(Canvas canvas, List<Offset> points, Color color) {
  final path = Path()..addPolygon(points, true);
  canvas.drawPath(path, Paint()..color = color);
}

void _drawBox(Canvas canvas, Size size, List<Color> shades) {
  final w = size.width;
  final h = size.height;
  _polygon(canvas, [
    Offset(w * .5, h * .06),
    Offset(w * .88, h * .27),
    Offset(w * .5, h * .48),
    Offset(w * .12, h * .27),
  ], shades[0]);
  _polygon(canvas, [
    Offset(w * .12, h * .27),
    Offset(w * .5, h * .48),
    Offset(w * .5, h * .94),
    Offset(w * .12, h * .72),
  ], shades[1]);
  _polygon(canvas, [
    Offset(w * .88, h * .27),
    Offset(w * .5, h * .48),
    Offset(w * .5, h * .94),
    Offset(w * .88, h * .72),
  ], shades[2]);
  _polygon(canvas, [
    Offset(w * .44, h * .42),
    Offset(w * .56, h * .48),
    Offset(w * .56, h * .58),
    Offset(w * .44, h * .52),
  ], const Color(0x30000000));
}

void _drawLockBottom(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  _drawBox(canvas, size, brownShades);
  _polygon(canvas, [
    Offset(w * .12, h * .60),
    Offset(w * .26, h * .40),
    Offset(w * .5, h * .52),
    Offset(w * .36, h * .72),
  ], const Color(0xFFF0C88A));
  _polygon(canvas, [
    Offset(w * .88, h * .60),
    Offset(w * .74, h * .40),
    Offset(w * .5, h * .52),
    Offset(w * .64, h * .72),
  ], const Color(0xFFF0C88A));
}

void _drawPaperRoll(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  final rect = Rect.fromLTWH(w * .3, h * .30, w * .52, h * .45);
  canvas.drawRect(
    rect,
    Paint()..color = const Color(0xFFE9BD7C),
  );
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(w * .3, h * .52),
      width: w * .22,
      height: h * .46,
    ),
    Paint()..color = const Color(0xFFF0C88A),
  );
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(w * .3, h * .52),
      width: w * .08,
      height: h * .17,
    ),
    Paint()..color = const Color(0xFF9A6A3A),
  );
}

void _drawSheets(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  for (var i = 0; i < 3; i++) {
    final offset = i * h * .16;
    _polygon(canvas, [
      Offset(w * .18, h * .78 - offset),
      Offset(w * .72, h * .66 - offset),
      Offset(w * .84, h * .28 - offset),
      Offset(w * .30, h * .40 - offset),
    ], [
      const Color(0xFF9A6A3A),
      const Color(0xFFB9854F),
      const Color(0xFFF0C88A),
    ][i]);
  }
}

void _drawPly(Canvas canvas, Size size, int count) {
  final w = size.width;
  final h = size.height;
  const linerColor = Color(0xFFC99560);
  if (count == 1) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .04, h * .36, w * .92, h * .28),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFE6E1D8),
    );
    return;
  }
  final liners = (count + 1) ~/ 2;
  final flutes = (count - 1) ~/ 2;
  final linerHeight = h * .06;
  final fluteHeight = h * .18;
  final total = liners * linerHeight + flutes * fluteHeight;
  var y = (h - total) / 2;

  void liner(double top) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .04, top, w * .92, linerHeight),
        const Radius.circular(2),
      ),
      Paint()..color = linerColor,
    );
  }

  liner(y);
  y += linerHeight;
  for (var i = 0; i < flutes; i++) {
    final wave = Path()..moveTo(w * .04, y + fluteHeight / 2);
    final step = (w * .92) / 14;
    for (var k = 0; k < 14; k++) {
      wave.quadraticBezierTo(
        w * .04 + step * (k + .25),
        y - fluteHeight * .05,
        w * .04 + step * (k + .5),
        y + fluteHeight / 2,
      );
      wave.quadraticBezierTo(
        w * .04 + step * (k + .75),
        y + fluteHeight * 1.05,
        w * .04 + step * (k + 1),
        y + fluteHeight / 2,
      );
    }
    canvas.drawPath(
      wave,
      Paint()
        ..color = const Color(0xFF7A5230)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    y += fluteHeight;
    liner(y);
    y += linerHeight;
  }
}

void _drawTray(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  _polygon(canvas, [
    Offset(w * .5, h * .30),
    Offset(w * .94, h * .52),
    Offset(w * .5, h * .74),
    Offset(w * .06, h * .52),
  ], const Color(0xFFC99560));
  _polygon(canvas, [
    Offset(w * .06, h * .52),
    Offset(w * .5, h * .74),
    Offset(w * .5, h * .92),
    Offset(w * .06, h * .69),
  ], const Color(0xFF9A6A3A));
  _polygon(canvas, [
    Offset(w * .94, h * .52),
    Offset(w * .5, h * .74),
    Offset(w * .5, h * .92),
    Offset(w * .94, h * .69),
  ], const Color(0xFF9A6A3A));
}

void _drawFlat(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  canvas.drawRect(
    Rect.fromLTWH(w * .12, h * .44, w * .76, h * .22),
    Paint()..color = const Color(0xFFB9854F),
  );
  canvas.drawRect(
    Rect.fromLTWH(w * .12, h * .18, w * .76, h * .18),
    Paint()..color = const Color(0xFFDFAE6F),
  );
  canvas.drawRect(
    Rect.fromLTWH(w * .12, h * .68, w * .76, h * .14),
    Paint()..color = const Color(0xFFDFAE6F),
  );
  final paint = Paint()
    ..color = const Color(0xFF7A5230)
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;
  for (final x in [.34, .56, .78]) {
    canvas.drawLine(
      Offset(w * x, h * .18),
      Offset(w * x, h * .82),
      paint,
    );
  }
}
