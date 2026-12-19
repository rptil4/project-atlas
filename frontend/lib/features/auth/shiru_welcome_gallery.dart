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
        child: SizedBox.square(
          dimension: sceneHeight,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F6F3),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD5ECE7)),
            ),
            clipBehavior: Clip.antiAlias,
            child: ShiruMascot(
              size: sceneHeight - 16,
              fit: BoxFit.contain,
              mood: ShiruMood.welcoming,
            ),
          ),
        ),
      ),
    );
  }
}
