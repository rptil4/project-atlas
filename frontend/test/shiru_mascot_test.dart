import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/features/auth/shiru_mascot.dart';

void main() {
  group('Shiru individual expression asset mapping', () {
    test('maps each mood to its own uploaded portrait', () {
      const expected = <ShiruMood, String>{
        ShiruMood.welcoming: 'shiru_mood_atlas1.webp',
        ShiruMood.happy: 'shiru_mood_atlas2.webp',
        ShiruMood.celebrating: 'shiru_mood_atlas3.webp',
        ShiruMood.thoughtful: 'shiru_mood_atlas4.webp',
        ShiruMood.worried: 'shiru_mood_atlas5.webp',
        ShiruMood.concerned: 'shiru_mood_atlas6.webp',
        ShiruMood.friendly: 'shiru_mood_atlas7.webp',
        ShiruMood.attentive: 'shiru_mood_atlas8.webp',
        ShiruMood.sleepy: 'shiru_mood_atlas9.webp',
        ShiruMood.helpful: 'shiru_mood_atlas10.webp',
      };

      for (final entry in expected.entries) {
        expect(
          ShiruMascot(mood: entry.key).expressionAsset.split('/').last,
          entry.value,
          reason: '${entry.key} should use ${entry.value}',
        );
      }
    });
  });
}
