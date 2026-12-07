import 'dart:async';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../data/repositories/search_repository.dart';
import '../domain/models.dart';
import '../domain/text_normalize.dart';
import 'pick/album_pick_page.dart';

class SearchViewModel extends ChangeNotifier {
  SearchViewModel({SearchRepository? repository})
      : _repo = repository ?? SearchRepository();

  final SearchRepository _repo;

  String keywordInput = '';
  bool requireAll = false;
  bool forceReindex = false;
  List<AssetEntity> selectedAssets = [];
  String sourceLabel = '尚未选图';
  ScanSnapshot snapshot = const ScanSnapshot();
  int cacheCount = 0;

  bool get isBusy =>
      snapshot.phase == ScanPhase.preparing ||
      snapshot.phase == ScanPhase.indexing ||
      snapshot.phase == ScanPhase.searching;

  Future<void> refreshCacheCount() async {
    cacheCount = await _repo.cache.count();
    notifyListeners();
  }

  void setKeywordInput(String value) {
    keywordInput = value;
    notifyListeners();
  }

  void setRequireAll(bool value) {
    requireAll = value;
    notifyListeners();
  }

  void setForceReindex(bool value) {
    forceReindex = value;
    notifyListeners();
  }

  Future<void> pickRecent(BuildContext context) async {
    final assets = await Navigator.of(context).push<List<AssetEntity>>(
      MaterialPageRoute(
        builder: (_) => AlbumPickPage(
          title: '最近图片',
          initialSelected: selectedAssets,
          loadAssets: () => _repo.photos.loadRecentImages(),
        ),
      ),
    );
    if (assets == null || assets.isEmpty) return;
    selectedAssets = assets;
    sourceLabel = '已选 ${assets.length} 张（最近）';
    notifyListeners();
  }

  Future<void> pickScreenshots(BuildContext context) async {
    final assets = await Navigator.of(context).push<List<AssetEntity>>(
      MaterialPageRoute(
        builder: (_) => AlbumPickPage(
          title: '截图相册',
          initialSelected: selectedAssets,
          loadAssets: () => _repo.photos.loadScreenshotAlbum(),
        ),
      ),
    );
    if (assets == null || assets.isEmpty) return;
    selectedAssets = assets;
    sourceLabel = '已选 ${assets.length} 张（截图）';
    notifyListeners();
  }

  Future<void> buildIndex() async {
    if (selectedAssets.isEmpty) {
      snapshot = const ScanSnapshot(errorMessage: '请先选图（可全选）');
      notifyListeners();
      return;
    }

    await for (final next in _repo.buildIndex(
      assets: selectedAssets,
      force: forceReindex,
    )) {
      snapshot = next;
      notifyListeners();
    }
    await refreshCacheCount();
  }

  Future<void> searchIndex() async {
    final keywords = parseKeywords(keywordInput);
    if (keywords.isEmpty) {
      snapshot = const ScanSnapshot(errorMessage: '请输入至少一个关键词');
      notifyListeners();
      return;
    }

    snapshot = const ScanSnapshot(phase: ScanPhase.searching);
    notifyListeners();

    final result = await _repo.searchIndex(
      keywords: keywords,
      requireAll: requireAll,
    );
    snapshot = result;
    notifyListeners();
  }

  void cancel() => _repo.cancelScan();

  Future<void> exportCsv() => _repo.export.shareCsv(snapshot.hits);

  Future<void> clearCache() async {
    await _repo.cache.clear();
    await refreshCacheCount();
  }

  @override
  void dispose() {
    unawaited(_repo.dispose());
    super.dispose();
  }
}
