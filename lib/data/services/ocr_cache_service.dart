import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/models.dart';

class OcrCacheService {
  Database? _db;

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'tuwen_ocr_cache.db');
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ocr_cache (
            asset_id TEXT PRIMARY KEY NOT NULL,
            text TEXT NOT NULL,
            text_norm TEXT NOT NULL DEFAULT '',
            title TEXT NOT NULL DEFAULT '',
            album_name TEXT NOT NULL DEFAULT '',
            created_at INTEGER,
            width INTEGER NOT NULL DEFAULT 0,
            height INTEGER NOT NULL DEFAULT 0,
            content_hash TEXT,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_ocr_text_norm ON ocr_cache(text_norm)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE ocr_cache ADD COLUMN text_norm TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE ocr_cache ADD COLUMN title TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE ocr_cache ADD COLUMN album_name TEXT NOT NULL DEFAULT ''",
          );
          await db.execute('ALTER TABLE ocr_cache ADD COLUMN created_at INTEGER');
          await db.execute(
            'ALTER TABLE ocr_cache ADD COLUMN width INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE ocr_cache ADD COLUMN height INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_ocr_text_norm ON ocr_cache(text_norm)',
          );
        }
      },
    );
    return _db!;
  }

  OcrRecord _fromRow(Map<String, Object?> row) {
    final createdRaw = row['created_at'] as int?;
    return OcrRecord(
      assetId: row['asset_id'] as String,
      text: row['text'] as String,
      textNorm: (row['text_norm'] as String?) ?? '',
      title: (row['title'] as String?) ?? '',
      albumName: (row['album_name'] as String?) ?? '',
      createdAt: createdRaw == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(createdRaw),
      width: (row['width'] as int?) ?? 0,
      height: (row['height'] as int?) ?? 0,
      contentHash: row['content_hash'] as String?,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    );
  }

  Future<OcrRecord?> get(String assetId) async {
    final db = await _database();
    final rows = await db.query(
      'ocr_cache',
      where: 'asset_id = ?',
      whereArgs: [assetId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<void> put(OcrRecord record) async {
    final db = await _database();
    await db.insert(
      'ocr_cache',
      {
        'asset_id': record.assetId,
        'text': record.text,
        'text_norm': record.textNorm,
        'title': record.title,
        'album_name': record.albumName,
        'created_at': record.createdAt?.millisecondsSinceEpoch,
        'width': record.width,
        'height': record.height,
        'content_hash': record.contentHash,
        'updated_at': record.updatedAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OcrRecord>> listAll() async {
    final db = await _database();
    final rows = await db.query('ocr_cache', orderBy: 'updated_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<int> count() async {
    final db = await _database();
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM ocr_cache');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clear() async {
    final db = await _database();
    await db.delete('ocr_cache');
  }
}
