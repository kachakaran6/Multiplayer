class DeepLinkParser {
  const DeepLinkParser._();

  static final RegExp _codePattern = RegExp(r'^[A-Z0-9]{6}$');

  /// Extracts a normalized 6-character room code from a raw code, HTTPS link,
  /// or custom scheme URI (`playroom://join/ABCDEF`). Returns null if invalid.
  static String? extractRoomCode(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    String candidate = trimmed;
    final uri = Uri.tryParse(trimmed);
    if (uri != null && (uri.hasScheme || trimmed.contains('/join/'))) {
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segments.isNotEmpty) {
        final joinIdx = segments.indexOf('join');
        if (joinIdx != -1 && joinIdx + 1 < segments.length) {
          candidate = segments[joinIdx + 1];
        } else {
          candidate = segments.last;
        }
      }
    }

    final normalized = candidate.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    if (_codePattern.hasMatch(normalized)) {
      return normalized;
    }
    return null;
  }
}
