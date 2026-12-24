import 'package:flutter/material.dart';

/// Emotional states for the single, consistent Shiru character.
enum ShiruMood {
  welcoming, happy, celebrating, thoughtful, concerned,
  worried, helpful, attentive, friendly, sleepy,
}

/// Renders one of the ten individually uploaded Shiru expression portraits.
/// Each portrait is a separate asset; the old sprite-sheet crop is not used.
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

  String get expressionAsset => switch (mood) {
    ShiruMood.welcoming => 'assets/images/shiru/shiru_mood_atlas1.webp',
    ShiruMood.happy => 'assets/images/shiru/shiru_mood_atlas2.webp',
    ShiruMood.celebrating => 'assets/images/shiru/shiru_mood_atlas3.webp',
    ShiruMood.thoughtful => 'assets/images/shiru/shiru_mood_atlas4.webp',
    ShiruMood.worried => 'assets/images/shiru/shiru_mood_atlas5.webp',
    ShiruMood.concerned => 'assets/images/shiru/shiru_mood_atlas6.webp',
    ShiruMood.friendly => 'assets/images/shiru/shiru_mood_atlas7.webp',
    ShiruMood.attentive => 'assets/images/shiru/shiru_mood_atlas8.webp',
    ShiruMood.sleepy => 'assets/images/shiru/shiru_mood_atlas9.webp',
    ShiruMood.helpful => 'assets/images/shiru/shiru_mood_atlas10.webp',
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

  @override
  Widget build(BuildContext context) {
    final artwork = Image.asset(
      widget.expressionAsset,
      width: widget.size,
      height: widget.size,
      fit: widget.fit,
      alignment: Alignment.center,
      semanticLabel: 'Shiru, the ${widget.moodDescription} fluffy white puppy',
      errorBuilder: (context, error, stackTrace) => Image.asset(
        ShiruMascot.assetPath,
        width: widget.size,
        height: widget.size,
        fit: widget.fit,
        semanticLabel: 'Shiru, the ${widget.moodDescription} fluffy white puppy',
        errorBuilder: (_, __, ___) => Container(
          width: widget.size * .72,
          height: widget.size * .72,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFEAF5F2),
            shape: BoxShape.circle,
          ),
          child: const Text('S', style: TextStyle(
            color: Color(0xFF176B68), fontSize: 34, fontWeight: FontWeight.w800,
          )),
        ),
      ),
    );

    if (!widget.animate) return artwork;
    return AnimatedBuilder(
      animation: _controller,
      child: artwork,
      builder: (context, child) {
        final travel = switch (widget.mood) {
          ShiruMood.celebrating => 5.0,
          ShiruMood.worried || ShiruMood.concerned || ShiruMood.sleepy => 1.0,
          _ => 2.5,
        };
        return Transform.translate(
          offset: Offset(0, -travel * _controller.value),
          child: child,
        );
      },
    );
  }
}

/// A compact Shiru companion. Tap the card to reveal or tuck away a
/// lightweight contextual encouragement; no network call or heavy animation.
class ShiruCoachNote extends StatefulWidget {
  const ShiruCoachNote({
    super.key,
    required this.message,
    this.mood = ShiruMood.friendly,
    this.height = 92,
    this.expandedMessage,
  });

  final String message;
  final ShiruMood mood;
  final double height;
  final String? expandedMessage;

  @override
  State<ShiruCoachNote> createState() => _ShiruCoachNoteState();
}

class _ShiruCoachNoteState extends State<ShiruCoachNote> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final side = widget.height.clamp(76.0, 96.0).toDouble();
    final detail = widget.expandedMessage ??
        'Small steps make money habits easier. You can do this!';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F6F3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD5ECE7), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox.square(
                      dimension: side,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9F3EE),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFC8E9E2)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: ShiruMascot(
                              size: side - 8,
                              mood: widget.mood,
                              animate: true,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF176B68),
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _expanded ? .5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF176B68),
                        size: 22,
                      ),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10, left: 4, right: 4),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.72),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              detail,
                              style: const TextStyle(
                                color: Color(0xFF315F5B),
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
