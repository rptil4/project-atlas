import 'package:flutter/material.dart';

import 'shiru_mascot.dart';

/// Welcome hero for Shiru. It deliberately uses the one canonical mascot
/// asset rather than cycling through unrelated or inconsistent dog artwork.
class ShiruWelcomeGallery extends StatelessWidget {
  const ShiruWelcomeGallery({super.key, this.height = 184});

  final double height;

  @override
  Widget build(BuildContext context) {
    final sceneHeight = height.clamp(176.0, 248.0).toDouble();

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
