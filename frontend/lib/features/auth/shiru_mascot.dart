import 'package:flutter/material.dart';

/// A lightweight, original Shiru companion animation built with Flutter widgets.
class ShiruMascot extends StatefulWidget {
  const ShiruMascot({super.key, this.size = 124});

  final double size;

  @override
  State<ShiruMascot> createState() => _ShiruMascotState();
}

class _ShiruMascotState extends State<ShiruMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final lift = -5 * _controller.value;
        final tilt = (_controller.value - .5) * .08;
        return Transform.translate(
          offset: Offset(0, lift),
          child: Transform.rotate(
            angle: tilt,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFDDF3F0),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF167D7F).withValues(alpha: .13),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 18,
                    left: 19,
                    child: Transform.rotate(
                      angle: -.25,
                      child: _ear(),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    right: 19,
                    child: Transform.rotate(
                      angle: .25,
                      child: _ear(),
                    ),
                  ),
                  Container(
                    width: widget.size * .66,
                    height: widget.size * .62,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFEF8),
                      borderRadius: BorderRadius.circular(widget.size * .30),
                      border: Border.all(color: const Color(0xFFE9E8DF)),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: widget.size * .22,
                          left: widget.size * .16,
                          child: _eye(),
                        ),
                        Positioned(
                          top: widget.size * .22,
                          right: widget.size * .16,
                          child: _eye(),
                        ),
                        Positioned(
                          top: widget.size * .34,
                          child: Container(
                            width: 10,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFF59483F),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Positioned(
                          top: widget.size * .405,
                          child: Container(
                            width: 16,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE88D91),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          child: Text('⌣', style: TextStyle(
                            color: const Color(0xFF59483F),
                            fontSize: widget.size * .20,
                            height: .7,
                          )),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 13,
                    bottom: 18,
                    child: Transform.rotate(
                      angle: .2,
                      child: const Text('✦', style: TextStyle(
                        color: Color(0xFFD5A94B), fontSize: 19,
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ear() => Container(
    width: widget.size * .19,
    height: widget.size * .32,
    decoration: BoxDecoration(
      color: const Color(0xFFB88A62),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: const Color(0xFF9F7552)),
    ),
  );

  Widget _eye() => Container(
    width: 7,
    height: 10,
    decoration: BoxDecoration(
      color: const Color(0xFF342C28),
      borderRadius: BorderRadius.circular(8),
    ),
  );
}
