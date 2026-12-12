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
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 420.0;
        final sceneHeight = widget.height.clamp(176.0, 248.0).toDouble();

        return Column(
          children: [
            SizedBox(
              height: sceneHeight,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(left: 8, top: 14, child: _softBubble(34)),
                  Positioned(right: 10, bottom: 14, child: _softBubble(48)),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 900),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: .94, end: 1).animate(animation),
                          child: child,
                        ),
                      ),
                      child: SizedBox(
                        key: ValueKey(_activeScene),
                        width: availableWidth,
                        height: sceneHeight,
                        child: Image.asset(
                          _scenes[_activeScene],
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(
                              Icons.pets_rounded,
                              size: 76,
                              color: Color(0xFF167D7F),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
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
                  width: selected ? 20 : 6,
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
      },
    );
  }

  Widget _softBubble(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFEAF7F4),
        shape: BoxShape.circle,
      ),
    );
  }
}
