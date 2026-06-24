/// Utility helpers for handling HTML content in text displays.
///
/// The backend returns HTML-rich descriptions (e.g. "<p>Hello <br>world</p>"),
/// but many UI surfaces only need plain text. This keeps a single
/// implementation so all screens stay consistent.
class HtmlUtils {
  HtmlUtils._();

  static final RegExp _tagRegex = RegExp(r'<[^>]*>', multiLine: true);
  static final RegExp _whitespaceRegex = RegExp(r'\s+');

  /// Removes all HTML tags and decodes common HTML entities.
  /// Returns an empty string when [input] is null or empty.
  static String stripTags(dynamic input) {
    if (input == null) return '';
    final raw = input.toString();
    if (raw.isEmpty) return '';

    // Replace <br>, <br/>, <br /> with newlines
    var text = raw.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    // Replace </p>, </div> with newlines
    text = text.replaceAll(RegExp(r'</(p|div|h[1-6])>', caseSensitive: false), '\n');

    // Strip all remaining tags
    text = text.replaceAll(_tagRegex, '');

    // Decode common HTML entities
    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'");

    // Collapse excessive whitespace but preserve paragraph breaks
    text = text
        .split('\n')
        .map((line) => line.replaceAll(_whitespaceRegex, ' ').trim())
        .where((line) => line.isNotEmpty)
        .join('\n');

    return text.trim();
  }

  /// Returns a trimmed plain-text version, optionally limited to [maxLength]
  /// characters followed by an ellipsis.
  static String stripAndLimit(dynamic input, {int maxLength = 150}) {
    final clean = stripTags(input);
    if (clean.length <= maxLength) return clean;
    return '${clean.substring(0, maxLength).trimRight()}...';
  }
}
