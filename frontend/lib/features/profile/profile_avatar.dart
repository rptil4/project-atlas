import 'package:flutter/material.dart';

/// Friendly, selectable profile portraits. These are intentionally separate
/// from Shiru so the mascot remains the same character throughout the app.
class ProfileAvatarOption {
  const ProfileAvatarOption(this.id, this.label, this.emoji, this.background);

  final String id;
  final String label;
  final String emoji;
  final Color background;
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.avatarId,
    this.size = 48,
    this.showBorder = false,
  });

  final String avatarId;
  final double size;
  final bool showBorder;

  static const List<ProfileAvatarOption> options = [
    ProfileAvatarOption('girl', 'Girl', '👧', Color(0xFFFFE5EE)),
    ProfileAvatarOption('boy', 'Boy', '👦', Color(0xFFE1F0FF)),
    ProfileAvatarOption('woman', 'Woman', '👩', Color(0xFFFFEAD9)),
    ProfileAvatarOption('man', 'Man', '👨', Color(0xFFE5E9FF)),
    ProfileAvatarOption('uncle', 'Uncle', '👴', Color(0xFFE7F2E6)),
    ProfileAvatarOption('aunty', 'Aunty', '👵', Color(0xFFF3E7FF)),
  ];

  static String emojiFor(String id) {
    for (final option in options) {
      if (option.id == id) return option.emoji;
    }
    return options[2].emoji;
  }

  static ProfileAvatarOption optionFor(String id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    return options[2];
  }

  @override
  Widget build(BuildContext context) {
    final option = optionFor(avatarId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: option.background,
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(color: const Color(0xFF167D7F), width: 2.5)
            : Border.all(color: Colors.white, width: 1.5),
        boxShadow: showBorder
            ? [
                BoxShadow(
                  color: const Color(0xFF167D7F).withValues(alpha: .12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        option.emoji,
        style: TextStyle(fontSize: size * .57, height: 1),
      ),
    );
  }
}
