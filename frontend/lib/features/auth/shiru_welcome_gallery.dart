import 'package:flutter/material.dart';
import 'shiru_mascot.dart';

/// Welcome hero featuring Shiru's individual waving portrait, not an atlas.
class ShiruWelcomeGallery extends StatelessWidget {
  const ShiruWelcomeGallery({super.key, this.height = 184});

  final double height;

  @override
  Widget build(BuildContext context) {
    final sceneHeight = height.clamp(164.0, 210.0).toDouble();
    return SizedBox(
      height: sceneHeight,
      width: double.infinity,
      child: Center(
        child: ShiruMascot(
          size: sceneHeight,
          fit: BoxFit.contain,
          mood: ShiruMood.welcoming,
        ),
      ),
    );
  }
}
