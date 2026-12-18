import 'package:flutter/material.dart';

/// The single canonical Shiru character asset used throughout the app.
///
/// Keep the character artwork in one place so every screen displays the
/// exact same approved white puppy. Do not redraw or substitute the mascot.
class ShiruMascot extends StatefulWidget {
  const ShiruMascot({
    super.key,
    this.size = 124,
    this.animate = true,
    this.fit = BoxFit.contain,
  });

  final double size;
  final bool animate;
  final BoxFit fit;

  static const String assetPath =
      'assets/images/Cheerful White Puppy with Teal S Tag.webp';

  @override
  State<ShiruMascot> createState() => _ShiruMascotState();
}

class _ShiruMascotState extends State<ShiruMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant ShiruMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate == oldWidget.animate) return;
    if (widget.animate) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final artwork = Image.asset(
      ShiruMascot.assetPath,
      width: widget.size,
      height: widget.size,
      fit: widget.fit,
      semanticLabel: 'Shiru, the fluffy white puppy mascot',
      errorBuilder: (context, error, stackTrace) => Container(
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFEAF5F2),
          shape: BoxShape.circle,
        ),
        child: const Text(
          'S',
          style: TextStyle(
            color: Color(0xFF176B68),
            fontSize: 34,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );

    if (!widget.animate) return artwork;

    return AnimatedBuilder(
      animation: _controller,
      child: artwork,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -3.5 * _controller.value),
        child: Transform.rotate(
          angle: (_controller.value - .5) * .025,
          child: child,
        ),
      ),
    );
  }
}
