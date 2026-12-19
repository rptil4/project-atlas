import 'package:flutter/material.dart';

/// The six original profile portraits, kept separate from the Shiru mascot.
class ProfileAvatarOption {
  const ProfileAvatarOption(this.id, this.label, this.assetPath, this.legacyEmoji, this.background);

  final String id;
  final String label;
  final String assetPath;
  final String legacyEmoji;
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
    ProfileAvatarOption('girl', 'Girl', 'assets/images/shiru/1.webp', '👧', Color(0xFFFFE5EE)),
    ProfileAvatarOption('boy', 'Boy', 'assets/images/shiru/2.webp', '👦', Color(0xFFE1F0FF)),
    ProfileAvatarOption('woman', 'Woman', 'assets/images/shiru/3.webp', '👩', Color(0xFFFFEAD9)),
    ProfileAvatarOption('man', 'Man', 'assets/images/shiru/4.webp', '👨', Color(0xFFE5E9FF)),
    ProfileAvatarOption('uncle', 'Uncle', 'assets/images/shiru/5.webp', '👴', Color(0xFFE7F2E6)),
    ProfileAvatarOption('aunty', 'Aunty', 'assets/images/shiru/6.webp', '👵', Color(0xFFF3E7FF)),
  ];

  static ProfileAvatarOption optionFor(String id) {
    return options.firstWhere(
      (option) => option.id == id,
      orElse: () => options[2],
    );
  }

  /// Preserves compatibility with app versions that still read profile_emoji.
  static String emojiFor(String id) => optionFor(id).legacyEmoji;

  @override
  Widget build(BuildContext context) {
    final option = optionFor(avatarId);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .035),
      decoration: BoxDecoration(
        color: option.background,
        shape: BoxShape.circle,
        border: Border.all(
          color: showBorder ? const Color(0xFF167D7F) : Colors.white,
          width: showBorder ? 2.5 : 1.5,
        ),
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
      clipBehavior: Clip.antiAlias,
      child: ClipOval(
        child: Image.asset(
          option.assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          semanticLabel: '${option.label} profile picture',
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.person_rounded,
            size: size * .58,
            color: const Color(0xFF167D7F),
          ),
        ),
      ),
    );
  }
}
