import 'dart:math' as math;

import 'package:flutter/material.dart';

class OnboardingSquares extends StatelessWidget {
  const OnboardingSquares({
    required this.leftImage,
    required this.rightImage,
    super.key,
  });

  final String leftImage;
  final String rightImage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(300.0, constraints.maxWidth);
        final imageSize = width * 0.58;
        final imageTop = (width * 0.73 - imageSize) / 2;

        return SizedBox(
          width: width,
          height: width * 0.73,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: imageTop,
                width: imageSize,
                height: imageSize,
                child: Image.asset(leftImage, fit: BoxFit.contain),
              ),
              Positioned(
                left: width * 0.42,
                top: imageTop,
                width: imageSize,
                height: imageSize,
                child: Image.asset(rightImage, fit: BoxFit.contain),
              ),
            ],
          ),
        );
      },
    );
  }
}
