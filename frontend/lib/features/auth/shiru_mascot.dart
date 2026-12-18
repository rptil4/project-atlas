import 'package:flutter/material.dart';

/// Contextual emotional state for the one canonical Shiru character.
enum ShiruMood {
  welcoming, happy, celebrating, thoughtful, concerned, worried,
  helpful, attentive, friendly, sleepy,
}

/// Shared renderer for the approved Shiru puppy.
///
/// Every mood currently uses the approved canonical artwork. Mood-specific
/// motion and accessibility descriptions are applied here. Expression-specific
/// artwork must be approved before it is added; never substitute another dog.
class ShiruMascot extends StatefulWidget {
  const ShiruMascot({
    super.key,
    this.size = 124,
    this.animate = true,
    this.fit = BoxFit.contain,
    this.mood = ShiruMood.happy,
  });

  final double size;
  final bool animate;
  final BoxFit fit;
  final ShiruMood mood;

  static const String assetPath =
      'assets/images/Cheerful White Puppy with Teal S Tag.webp';

  String get moodDescription => switch (mood) {
        ShiruMood.welcoming => 'welcoming',
        ShiruMood.happy => 'happy',
        ShiruMood.celebrating => 'celebrating',
        ShiruMood.thoughtful => 'thinking',
        ShiruMood.concerned => 'concerned',
        ShiruMood.worried => 'worried but encouraging',
        ShiruMood.helpful => 'helpful',
        ShiruMood.attentive => 'listening',
        ShiruMood.friendly => 'friendly',
        ShiruMood.sleepy => 'sleepy',
      };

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
      semanticLabel: 'Shiru, the ${widget.moodDescription} fluffy white puppy',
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
      builder: (context, child) {
        final value = _controller.value;
        final verticalTravel = switch (widget.mood) {
          ShiruMood.celebrating => 8.0,
          ShiruMood.worried || ShiruMood.concerned => 1.5,
          ShiruMood.sleepy => 1.0,
          _ => 3.5,
        };
        final rotation = switch (widget.mood) {
          ShiruMood.thoughtful || ShiruMood.helpful => .012,
          ShiruMood.worried || ShiruMood.concerned => .006,
          ShiruMood.celebrating => .035,
          _ => .025,
        };
        return Transform.translate(
          offset: Offset(0, -verticalTravel * value),
          child: Transform.rotate(
            angle: (value - .5) * rotation,
            child: child,
          ),
        );
      },
    );
  }
}
