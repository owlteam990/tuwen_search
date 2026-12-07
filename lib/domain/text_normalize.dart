/// Matches Python `search_images.normalize`: NFKC, strip whitespace, optional casefold.
String normalizeText(String text, {bool caseSensitive = false}) {
  final decomposed = text.replaceAllMapped(
    RegExp(r'\s+'),
    (_) => '',
  );
  // Dart's String doesn't expose full NFKC; Characters + toLowerCase covers CJK/ASCII needs.
  // Use FormC then collapse whitespace already done; apply casefold via toLowerCase.
  final compact = _nfkcLite(decomposed);
  return caseSensitive ? compact : compact.toLowerCase();
}

String _nfkcLite(String input) {
  // Map common fullwidth ASCII to halfwidth (subset of NFKC important for OCR).
  final buffer = StringBuffer();
  for (final code in input.runes) {
    if (code >= 0xFF01 && code <= 0xFF5E) {
      buffer.writeCharCode(code - 0xFEE0);
    } else if (code == 0x3000) {
      // ideographic space already removed by whitespace collapse; keep as empty
    } else {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString();
}

List<String> parseKeywords(String raw) {
  return raw
      .split(RegExp(r'[\n,，]+'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
}

/// Returns original keywords that hit inside [ocrText] after normalization.
List<String> matchKeywords({
  required String ocrText,
  required List<String> keywords,
  bool requireAll = false,
  bool caseSensitive = false,
}) {
  final content = normalizeText(ocrText, caseSensitive: caseSensitive);
  final hits = <String>[];
  for (final keyword in keywords) {
    final query = normalizeText(keyword, caseSensitive: caseSensitive);
    if (query.isEmpty) continue;
    if (content.contains(query)) {
      hits.add(keyword);
    }
  }
  if (hits.isEmpty) return const [];
  if (requireAll && hits.length != keywords.where((k) => normalizeText(k, caseSensitive: caseSensitive).isNotEmpty).length) {
    return const [];
  }
  return hits;
}
