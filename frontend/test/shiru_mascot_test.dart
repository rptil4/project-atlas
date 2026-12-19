import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/features/auth/shiru_mascot.dart';

void main() {
  group('Shiru expression atlas mapping', () {
    test('maps each mood to its intended atlas cell', () {
      const expected = <ShiruMood, int>{
        ShiruMood.welcoming: 0,
        ShiruMood.happy: 1,
        ShiruMood.celebrating: 2,
        ShiruMood.thoughtful: 3,
        ShiruMood.worried: 4,
        ShiruMood.concerned: 5,
        ShiruMood.friendly: 6,
        ShiruMood.attentive: 7,
        ShiruMood.sleepy: 8,
        ShiruMood.helpful: 9,
      };

      for (final entry in expected.entries) {
        expect(
          ShiruMascot(mood: entry.key).moodCellIndex,
          entry.value,
          reason: '${entry.key} should use atlas cell ${entry.value}',
        );
      }
    });
  });
}
