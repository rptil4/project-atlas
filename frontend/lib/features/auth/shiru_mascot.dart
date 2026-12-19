import 'package:flutter/material.dart';

/// Contextual emotional state for the one canonical Shiru character.
enum ShiruMood {
  welcoming,
  happy,
  celebrating,
  thoughtful,
  concerned,
  worried,
  helpful,
  attentive,
  friendly,
  sleepy,
}

/// Shared renderer for Shiru's approved 5-column x 2-row expression atlas.
/// Each mood selects a different cell while retaining the same puppy design.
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
  static const String expressionAtlasPath =
      'assets/images/shiru/shiru_mood_atlas.webp';

  /// The uploaded atlas is ordered left-to-right, top-to-bottom.
  int get moodCellIndex => switch (mood) {
        ShiruMood.welcoming => 0,
        ShiruMood.happy => 1,
        ShiruMood.celebrating => 2,
        ShiruMood.thoughtful => 3,
        ShiruMood.worried => 4,
        ShiruMood.concerned => 5,
        ShiruMood.friendly => 6,
        ShiruMood.attentive => 7,
        ShiruMood.sleepy => 8,
        ShiruMood.helpful => 9,
      };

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

  Widget _expressionArtwork() {
    final index = widget.moodCellIndex;
    final column = index % 5;
    final row = index ~/ 5;

    // The source atlas is 1200x800. Each of its five columns and two rows
    // therefore has a 240x400 portrait cell (0.6 aspect ratio).
    return Align(
      widthFactor: .2,
      heightFactor: .5,
      alignment: Alignment(-1 + (column * .5), row == 0 ? -1 : 1),
      child: Image.asset(
        ShiruMascot.expressionAtlasPath,
        width: widget.size * 3,
        height: widget.size * 2,
        fit: BoxFit.fill,
        semanticLabel: 'Shiru, the ${widget.moodDescription} fluffy white puppy',
        errorBuilder: (context, error, stackTrace) => Image.asset(
          ShiruMascot.assetPath,
          width: widget.size * .6,
          height: widget.size,
          fit: widget.fit,
          semanticLabel: 'Shiru, the ${widget.moodDescription} fluffy white puppy',
          errorBuilder: (context, error, stackTrace) => Container(
            width: widget.size * .6,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final artwork = _expressionArtwork();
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
