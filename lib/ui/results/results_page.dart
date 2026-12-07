import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models.dart';
import '../search_view_model.dart';
import '../theme.dart';
import 'detail_page.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    final hits = vm.snapshot.hits;

    return Scaffold(
      appBar: AppBar(
        title: Text('命中 ${hits.length}'),
        actions: [
          IconButton(
            tooltip: '导出 CSV',
            onPressed: hits.isEmpty ? null : () => vm.exportCsv(),
            icon: const Icon(Icons.ios_share),
          ),
        ],
      ),
      body: hits.isEmpty
          ? const Center(
              child: Text(
                '没有命中',
                style: TextStyle(color: TuwenColors.muted),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: hits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final hit = hits[index];
                return _HitTile(hit: hit);
              },
            ),
    );
  }
}

class _HitTile extends StatelessWidget {
  const _HitTile({required this.hit});

  final SearchHit hit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: hit.thumbnailBytes == null
            ? const SizedBox(
                width: 56,
                height: 56,
                child: Icon(Icons.image_not_supported),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  hit.thumbnailBytes!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
        title: Text(hit.image.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '命中：${hit.matchedKeywords.join(' · ')}',
              style: const TextStyle(color: TuwenColors.ok, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              hit.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: TuwenColors.muted, fontSize: 12),
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DetailPage(hit: hit)),
          );
        },
      ),
    );
  }
}
