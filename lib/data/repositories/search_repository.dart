import 'package:photo_manager/photo_manager.dart';

import '../../domain/models.dart';
import '../../domain/text_normalize.dart';
import '../services/export_service.dart';
import '../services/ocr_cache_service.dart';
import '../services/ocr_service.dart';
import '../services/photo_service.dart';

class SearchRepository {
  SearchRepository({
    PhotoService? photoService,
    OcrService? ocrService,
    OcrCacheService? cacheService,
    ExportService? exportService,
  })  : _photos = photoService ?? PhotoService(),
        _ocr = ocrService ?? OcrService(),
        _cache = cacheService ?? OcrCacheService(),
        _export = exportService ?? ExportService();

  final PhotoService _photos;
  final OcrService _ocr;
  final OcrCacheService _cache;
  final ExportService _export;

  bool _cancelRequested = false;

  PhotoService get photos => _photos;
  ExportService get export => _export;
  OcrCacheService get cache => _cache;

  void cancelScan() => _cancelRequested = true;

  /// OCR selected assets into local index. Skips already-indexed ids unless [force].
  Stream<ScanSnapshot> buildIndex({
    required List<AssetEntity> assets,
    bool force = false,
  }) async* {
    _cancelRequested = false;
    var processed = 0;
    var indexed = 0;
    var failed = 0;
    var skipped = 0;

    yield ScanSnapshot(phase: ScanPhase.preparing, total: assets.length);

    for (final asset in assets) {
      if (_cancelRequested) {
        yield ScanSnapshot(
          phase: ScanPhase.cancelled,
          total: assets.length,
          processed: processed,
          matched: indexed,
          failed: failed,
          skipped: skipped,
        );
        return;
      }

      final media = await _photos.toMediaImageWithAlbum(asset);
      yield ScanSnapshot(
        phase: ScanPhase.indexing,
        total: assets.length,
        processed: processed,
        matched: indexed,
        failed: failed,
        skipped: skipped,
        currentName: media.title,
      );

      try {
        final existing = await _cache.get(asset.id);
        if (existing != null && !force) {
          skipped += 1;
        } else {
          final file = await _photos.materializeTemp(asset);
          final text = await _ocr.recognizeFile(file);
          await _cache.put(
            OcrRecord(
              assetId: asset.id,
              text: text,
              textNorm: normalizeText(text),
              title: media.title,
              albumName: media.albumName,
              createdAt: media.createdAt,
              width: media.width,
              height: media.height,
              updatedAt: DateTime.now(),
            ),
          );
          indexed += 1;
        }
      } catch (e, st) {
        failed += 1;
        // ignore: avoid_print
        print('Index failed for ${asset.id}: $e\n$st');
      }

      processed += 1;
      yield ScanSnapshot(
        phase: ScanPhase.indexing,
        total: assets.length,
        processed: processed,
        matched: indexed,
        failed: failed,
        skipped: skipped,
        currentName: media.title,
      );
    }

    yield ScanSnapshot(
      phase: ScanPhase.done,
      total: assets.length,
      processed: processed,
      matched: indexed,
      failed: failed,
      skipped: skipped,
    );
  }

  /// Search only against local OCR index. No OCR during search.
  Future<ScanSnapshot> searchIndex({
    required List<String> keywords,
    bool requireAll = false,
  }) async {
    final records = await _cache.listAll();
    if (records.isEmpty) {
      return const ScanSnapshot(
        phase: ScanPhase.done,
        errorMessage: '索引为空，请先选图并建立索引',
      );
    }

    final hits = <SearchHit>[];
    for (final record in records) {
      final matchedKeywords = matchKeywords(
        ocrText: record.text,
        keywords: keywords,
        requireAll: requireAll,
      );
      if (matchedKeywords.isEmpty) continue;

      final thumb = await _photos.thumbnailById(record.assetId);
      hits.add(
        SearchHit(
          image: record.asMediaImage,
          matchedKeywords: matchedKeywords,
          ocrText: record.text,
          thumbnailBytes: thumb,
        ),
      );
    }

    return ScanSnapshot(
      phase: ScanPhase.done,
      total: records.length,
      processed: records.length,
      matched: hits.length,
      hits: List.unmodifiable(hits),
    );
  }

  Future<void> dispose() => _ocr.dispose();
}
