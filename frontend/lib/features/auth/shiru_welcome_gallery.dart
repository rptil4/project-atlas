import 'dart:async';

import 'package:flutter/material.dart';

/// A rotating welcome gallery using the Shiro scenes supplied for Shiru.
class ShiruWelcomeGallery extends StatefulWidget {
  const ShiruWelcomeGallery({super.key, this.height = 184});

  final double height;

  @override
  State<ShiruWelcomeGallery> createState() => _ShiruWelcomeGalleryState();
}

class _ShiruWelcomeGalleryState extends State<ShiruWelcomeGallery> {
  static const _scenes = [
    'assets/images/welcome_shiro_garden.webp',
    'assets/images/welcome_shiro_run.webp',
    'assets/images/welcome_shiro_dance.webp',
  ];

  int _activeScene = 0;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() => _activeScene = (_activeScene + 1) % _scenes.length);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 850),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: .97, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: Container(
                key: ValueKey(_activeScene),
                width: double.infinity,
                color: const Color(0xFFEAF7F4),
                alignment: Alignment.center,
                child: Image.asset(
                  _scenes[_activeScene],
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: widget.height,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.pets_rounded,
                    size: 72,
                    color: Color(0xFF167D7F),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_scenes.length, (index) {
            final selected = index == _activeScene;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: selected ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF167D7F)
                    : const Color(0xFFB8D8D3),
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        ),
      ],
    );
  }
}
