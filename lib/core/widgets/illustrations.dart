import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/core/constants/app_constants.dart';

class OnboardingSquares extends StatelessWidget {
  const OnboardingSquares({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.18,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.primaryMuted,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(28, 10),
            child: Transform.rotate(
              angle: 0.22,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptySearchIllustration extends StatelessWidget {
  const EmptySearchIllustration({super.key, this.size = 180});

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return CustomPaint(
      size: Size.square(size),
      painter: _PersonSearchPainter(color: color),
    );
  }
}

class _PersonSearchPainter extends CustomPainter {
  _PersonSearchPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    canvas.drawCircle(Offset(w * 0.38, h * 0.22), w * 0.08, paint);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.38, h * 0.52), radius: w * 0.18),
      3.6,
      2.2,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.30, h * 0.70),
      Offset(w * 0.30, h * 0.90),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.46, h * 0.70),
      Offset(w * 0.46, h * 0.90),
      paint,
    );
    canvas.drawCircle(Offset(w * 0.68, h * 0.42), w * 0.12, paint);
    canvas.drawLine(
      Offset(w * 0.77, h * 0.51),
      Offset(w * 0.88, h * 0.64),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PersonSearchPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
