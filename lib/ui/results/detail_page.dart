import 'package:flutter/material.dart';

import '../../domain/models.dart';
import '../theme.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.hit});

  final SearchHit hit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(hit.image.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (hit.thumbnailBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                hit.thumbnailBytes!,
                fit: BoxFit.cover,
                height: 240,
                width: double.infinity,
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: hit.matchedKeywords
                .map(
                  (k) => Chip(
                    label: Text(k),
                    backgroundColor: TuwenColors.chip,
                    side: const BorderSide(color: TuwenColors.accent),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          Text(
            '创建：${hit.image.createdAt?.toLocal().toString() ?? '未知'}',
            style: const TextStyle(color: TuwenColors.muted),
          ),
          const SizedBox(height: 16),
          const Text(
            '识别文字',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          SelectableText(
            hit.ocrText.isEmpty ? '（无文字）' : hit.ocrText,
            style: const TextStyle(height: 1.5, color: TuwenColors.text),
          ),
        ],
      ),
    );
  }
}
