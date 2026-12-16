import 'package:flutter/material.dart';

import 'shiru_mascot.dart';

/// Welcome artwork uses the approved Shiru master character only.
class ShiruWelcomeGallery extends StatelessWidget {
  const ShiruWelcomeGallery({super.key, this.height = 184});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height.clamp(176.0, 248.0).toDouble(),
      width: double.infinity,
      child: const Center(
        child: ShiruMascot(size: 224),
      ),
    );
  }
}
