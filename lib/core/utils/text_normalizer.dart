/// Arabic text normalization used by the search system so users find
/// "بيك اثرونوس" whether it is written with/without diacritics or with
/// different alef/hamza/ya/ta-marbuta forms.
extension ArabicTextNormalizer on String {
  String normalizeArabic() {
    String s = this;

    // Strip harakat, tanween, shadda, sukun, tatweel.
    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');

    // Normalize alef/hamza variants.
    s = s.replaceAll(RegExp('[\u0622\u0623\u0625\u0627]'), 'ا');

    // Hamza on waw/ya carriers.
    s = s.replaceAll('\u0624', 'و');
    s = s.replaceAll('\u0626', 'ي');

    // Alef maqsura -> ya, ta marbuta -> ha.
    s = s.replaceAll('\u0649', 'ي');
    s = s.replaceAll('\u0629', 'ه');

    return s.trim().toLowerCase();
  }
}

/// True if [haystack] contains the normalized [query].
bool matchesNormalized(String haystack, String query) {
  final String nHaystack = haystack.normalizeArabic();
  final String nQuery = query.normalizeArabic();
  if (nQuery.isEmpty) return true;
  return nHaystack.contains(nQuery);
}
