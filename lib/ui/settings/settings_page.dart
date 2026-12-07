import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../search_view_model.dart';
import '../theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('文字索引'),
              subtitle: Text('已索引 ${vm.cacheCount} 张；搜索只读索引'),
              trailing: TextButton(
                onPressed: () async {
                  await vm.clearCache();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('缓存已清空')),
                    );
                  }
                },
                child: const Text('清空'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '隐私',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '图文搜在设备本地完成 OCR 与关键词匹配。'
                    '不上传图片、不调用云端 OCR API、无账号体系。'
                    '系统/ML Kit 可能在首次使用时由系统下载离线文字模型，此后可断网使用。',
                    style: TextStyle(color: TuwenColors.muted, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              title: Text('关于 图文搜'),
              subtitle: Text('v1 内测 · 认的是字，不是 IMG_4821\nOCR 语言：简体中文 + 英文'),
            ),
          ),
        ],
      ),
    );
  }
}
