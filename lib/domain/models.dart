import 'dart:typed_data';

enum ScanPhase { idle, preparing, indexing, searching, done, cancelled }

class MediaImage {
  const MediaImage({
    required this.id,
    required this.title,
    required this.albumName,
    required this.createdAt,
    required this.width,
    required this.height,
  });

  final String id;
  final String title;
  final String albumName;
  final DateTime? createdAt;
  final int width;
  final int height;
}

class OcrRecord {
  const OcrRecord({
    required this.assetId,
    required this.text,
    required this.textNorm,
    required this.updatedAt,
    this.title = '',
    this.albumName = '',
    this.createdAt,
    this.width = 0,
    this.height = 0,
    this.contentHash,
  });

  final String assetId;
  final String text;
  final String textNorm;
  final String title;
  final String albumName;
  final DateTime? createdAt;
  final int width;
  final int height;
  final DateTime updatedAt;
  final String? contentHash;

  MediaImage get asMediaImage => MediaImage(
        id: assetId,
        title: title.isEmpty ? assetId : title,
        albumName: albumName,
        createdAt: createdAt,
        width: width,
        height: height,
      );
}

class SearchHit {
  const SearchHit({
    required this.image,
    required this.matchedKeywords,
    required this.ocrText,
    this.thumbnailBytes,
  });

  final MediaImage image;
  final List<String> matchedKeywords;
  final String ocrText;
  final Uint8List? thumbnailBytes;

  String get summary {
    final oneLine = ocrText.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (oneLine.length <= 80) return oneLine;
    return '${oneLine.substring(0, 80)}…';
  }
}

class ScanSnapshot {
  const ScanSnapshot({
    this.phase = ScanPhase.idle,
    this.total = 0,
    this.processed = 0,
    this.matched = 0,
    this.failed = 0,
    this.skipped = 0,
    this.currentName = '',
    this.hits = const [],
    this.errorMessage,
  });

  final ScanPhase phase;
  final int total;
  final int processed;
  final int matched;
  final int failed;
  final int skipped;
  final String currentName;
  final List<SearchHit> hits;
  final String? errorMessage;

  ScanSnapshot copyWith({
    ScanPhase? phase,
    int? total,
    int? processed,
    int? matched,
    int? failed,
    int? skipped,
    String? currentName,
    List<SearchHit>? hits,
    String? errorMessage,
  }) {
    return ScanSnapshot(
      phase: phase ?? this.phase,
      total: total ?? this.total,
      processed: processed ?? this.processed,
      matched: matched ?? this.matched,
      failed: failed ?? this.failed,
      skipped: skipped ?? this.skipped,
      currentName: currentName ?? this.currentName,
      hits: hits ?? this.hits,
      errorMessage: errorMessage,
    );
  }
}
