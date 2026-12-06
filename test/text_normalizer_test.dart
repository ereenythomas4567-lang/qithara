import 'package:flutter_test/flutter_test.dart';
import 'package:qithara/core/utils/text_normalizer.dart';

void main() {
  group('Arabic normalization', () {
    test('matches with/without diacritics', () {
      expect('بِيكْ أَثْرُونُوس'.normalizeArabic(),
          'بيك اثرونوس'.normalizeArabic());
    });

    test('matches alef/hamza variants', () {
      expect('أثرونوس'.normalizeArabic(), 'اثرونوس'.normalizeArabic());
      expect('إبرام'.normalizeArabic(), 'ابرام'.normalizeArabic());
    });

    test('matches ta marbuta and alef maqsura', () {
      expect('مریم'.normalizeArabic(), 'مريم'.normalizeArabic());
      expect('مدرسة'.normalizeArabic(), 'مدرسه'.normalizeArabic());
    });

    test('is case-insensitive for Latin text', () {
      expect('ATHRONOS'.normalizeArabic(), 'athronos'.normalizeArabic());
    });

    test('matchesNormalized finds substrings', () {
      expect(matchesNormalized('بيك اثرونوس الباسيلي', 'اثرونوس'), isTrue);
      expect(matchesNormalized('بيك اثرونوس', 'بيك اثرونوس'), isTrue);
      expect(matchesNormalized('غبطه', 'غبطة'), isTrue);
      expect(matchesNormalized('كيريالايسون', 'بيك'), isFalse);
    });
  });
}
