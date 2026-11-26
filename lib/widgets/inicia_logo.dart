import 'package:flutter/material.dart';

class IniciaLogo extends StatelessWidget {
  final double size;

  const IniciaLogo({
    super.key,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo.png',
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback en caso de que aún no se haya copiado logo.png a assets/images/
            return _VectorLogo(size: size);
          },
        ),
      ],
    );
  }
}

class _VectorLogo extends StatelessWidget {
  final double size;

  const _VectorLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size * 1.6,
          height: size,
          child: CustomPaint(
            painter: _LogoPainter(),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'ÍNICIA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 3.0,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Instituto de Innovación y Ciencias Aplicadas',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cyanPaint = Paint()
      ..color = const Color(0xFF00A8E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.12
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = const Color(0xFF00A8E8)
      ..style = PaintingStyle.fill;

    final whiteDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Draw right circle loop
    final rightCenter = Offset(w * 0.68, h * 0.45);
    final radius = h * 0.32;
    canvas.drawArc(
      Rect.fromCircle(center: rightCenter, radius: radius),
      -0.5,
      5.2,
      false,
      cyanPaint,
    );

    // Draw left network wave curve
    final path = Path();
    path.moveTo(w * 0.15, h * 0.3);
    path.cubicTo(
      w * 0.2, h * 0.8,
      w * 0.4, h * 0.85,
      w * 0.52, h * 0.4,
    );
    canvas.drawPath(path, cyanPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF00A8E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    // Connect node lines
    canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.35, h * 0.65), linePaint);
    canvas.drawLine(Offset(w * 0.35, h * 0.65), Offset(w * 0.48, h * 0.52), linePaint);
    canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.48, h * 0.52), linePaint);

    // Node dots
    final nodePoints = [
      Offset(w * 0.2, h * 0.5),
      Offset(w * 0.35, h * 0.65),
      Offset(w * 0.48, h * 0.52),
      Offset(w * 0.45, h * 0.72),
    ];

    for (var pt in nodePoints) {
      canvas.drawCircle(pt, 6, dotPaint);
      canvas.drawCircle(pt, 3, whiteDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
