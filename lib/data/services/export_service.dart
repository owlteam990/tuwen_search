import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/models.dart';

class ExportService {
  Future<File> writeMatchesCsv(List<SearchHit> hits) async {
    final rows = <List<String>>[
      ['图片标识', '文件名', '相册', '命中关键词', '识别文字', '创建时间'],
      ...hits.map(
        (hit) => [
          hit.image.id,
          hit.image.title,
          hit.image.albumName,
          hit.matchedKeywords.join(' | '),
          hit.ocrText,
          hit.image.createdAt?.toIso8601String() ?? '',
        ],
      ),
    ];
    final csv = const ListToCsvConverter().convert(rows);
    // UTF-8 BOM for Excel
    final content = '\uFEFF$csv';
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/matches_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsString(content, flush: true);
    return file;
  }

  Future<void> shareCsv(List<SearchHit> hits) async {
    final file = await writeMatchesCsv(hits);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: '图文搜命中结果',
        text: '共 ${hits.length} 条命中（本机导出，未上传）',
      ),
    );
  }
}
