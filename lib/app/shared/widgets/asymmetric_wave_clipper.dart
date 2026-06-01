import 'package:flutter/material.dart';

class AsymmetricWaveClipper extends CustomClipper<Path> {
  const AsymmetricWaveClipper({
    this.curveRadius = 38,
    this.dropOffset = 26,
    this.smoothTransition = 10,
  });

  final double curveRadius;
  final double dropOffset;
  final double smoothTransition;

  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, dropOffset);

    path.quadraticBezierTo(
      curveRadius * 0.35,
      dropOffset + (curveRadius * 0.65),
      curveRadius * 0.8,
      dropOffset + (curveRadius * 0.15),
    );

    path.quadraticBezierTo(
      curveRadius + smoothTransition,
      dropOffset,
      curveRadius + (smoothTransition * 2),
      dropOffset,
    );

    path.lineTo(size.width, dropOffset);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant AsymmetricWaveClipper oldClipper) {
    return oldClipper.curveRadius != curveRadius ||
        oldClipper.dropOffset != dropOffset ||
        oldClipper.smoothTransition != smoothTransition;
  }
}