import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models.dart';
import '../results/results_page.dart';
import '../search_view_model.dart';
import '../settings/settings_page.dart';
import '../theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final vm = context.read<SearchViewModel>();
    _controller = TextEditingController(text: vm.keywordInput);
    vm.refreshCacheCount();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    final snap = vm.snapshot;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('图文搜', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              '0 上传 · 先索引再搜索',
              style: TextStyle(fontSize: 12, color: TuwenColors.muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Text(
            '认的是字，不是文件名',
            style: TextStyle(
              color: TuwenColors.accent,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('本地索引'),
              subtitle: Text(
                '已索引 ${vm.cacheCount} 张 · 搜索只读索引，不再 OCR',
                style: const TextStyle(color: TuwenColors.muted, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 3,
            onChanged: vm.setKeywordInput,
            decoration: const InputDecoration(
              labelText: '关键词',
              hintText: '例如：付款成功\n多个词用逗号或换行分隔',
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('全部命中'),
            subtitle: Text(
              vm.requireAll ? '必须同时包含所有关键词' : '任意一个关键词即可',
              style: const TextStyle(color: TuwenColors.muted, fontSize: 12),
            ),
            value: vm.requireAll,
            onChanged: vm.isBusy ? null : vm.setRequireAll,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vm.sourceLabel,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '选图页支持全选 / 反选 / 清空',
                    style: TextStyle(color: TuwenColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              vm.isBusy ? null : () => vm.pickRecent(context),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('选最近图'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: vm.isBusy
                              ? null
                              : () => vm.pickScreenshots(context),
                          icon: const Icon(Icons.screenshot_monitor),
                          label: const Text('选截图'),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('强制重建索引'),
                    subtitle: const Text(
                      '关闭时跳过已索引图片',
                      style: TextStyle(color: TuwenColors.muted, fontSize: 12),
                    ),
                    value: vm.forceReindex,
                    onChanged: vm.isBusy ? null : vm.setForceReindex,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: vm.isBusy ? null : () => vm.buildIndex(),
                  child: const Text('建立索引'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: vm.isBusy ? null : () => vm.searchIndex(),
                  child: Text(vm.isBusy ? '处理中…' : '搜索索引'),
                ),
              ),
            ],
          ),
          if (vm.isBusy) ...[
            const SizedBox(height: 16),
            _ProgressCard(snapshot: snap, onCancel: vm.cancel),
          ],
          if (snap.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              snap.errorMessage!,
              style: const TextStyle(color: TuwenColors.warn),
            ),
          ],
          if (snap.phase == ScanPhase.done ||
              snap.phase == ScanPhase.cancelled) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: Text(_doneTitle(snap)),
                subtitle: Text(
                  _doneSubtitle(snap),
                  style: const TextStyle(color: TuwenColors.muted),
                ),
                trailing:
                    snap.hits.isEmpty ? null : const Icon(Icons.chevron_right),
                onTap: snap.hits.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ResultsPage(),
                          ),
                        );
                      },
              ),
            ),
          ],
          if (snap.hits.isNotEmpty && !vm.isBusy) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => vm.exportCsv(),
              icon: const Icon(Icons.table_view),
              label: Text('导出 CSV（${snap.hits.length}）'),
            ),
          ],
        ],
      ),
    );
  }

  String _doneTitle(ScanSnapshot snap) {
    if (snap.phase == ScanPhase.cancelled) return '已取消';
    if (snap.hits.isNotEmpty) return '搜索完成';
    return '索引完成';
  }

  String _doneSubtitle(ScanSnapshot snap) {
    if (snap.hits.isNotEmpty) {
      return '索引 ${snap.total} · 命中 ${snap.matched}';
    }
    return '处理 ${snap.total} · 新建 ${snap.matched} · 跳过 ${snap.skipped} · 失败 ${snap.failed}';
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.snapshot, required this.onCancel});

  final ScanSnapshot snapshot;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final isSearch = snapshot.phase == ScanPhase.searching;
    final progress = snapshot.total == 0
        ? null
        : snapshot.processed / snapshot.total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isSearch
                  ? '正在搜索索引…'
                  : '[${snapshot.processed}/${snapshot.total}] ${snapshot.currentName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress?.clamp(0.0, 1.0),
              color: TuwenColors.accent,
              backgroundColor: TuwenColors.chip,
            ),
            if (!isSearch) ...[
              const SizedBox(height: 8),
              Text(
                '新建 ${snapshot.matched} · 跳过 ${snapshot.skipped} · 失败 ${snapshot.failed}',
                style: const TextStyle(color: TuwenColors.muted, fontSize: 12),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onCancel,
                  child: const Text('取消'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
