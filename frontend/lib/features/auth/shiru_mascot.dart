import 'package:flutter/material.dart';

/// Displays the single approved Shiru character artwork.
/// Keep this asset as the source of truth for mascot identity across the app.
class ShiruMascot extends StatelessWidget {
  const ShiruMascot({super.key, this.size = 124, this.fit = BoxFit.contain});

  final double size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/shiru_mascot_master.webp',
        fit: fit,
        alignment: Alignment.center,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.pets_rounded,
          color: Color(0xFF167D7F),
          size: 48,
        ),
      ),
    );
  }
}
