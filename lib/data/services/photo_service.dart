import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../domain/models.dart';

class PhotoService {
  static const _screenshotNames = {
    'screenshots',
    'screenshot',
    '截屏',
    '截图',
    '螢幕快照',
    '螢幕截圖',
  };

  Future<bool> requestPermission() async {
    final state = await PhotoManager.requestPermissionExtend();
    return state.isAuth || state.hasAccess;
  }

  Future<List<AssetEntity>> loadScreenshotAlbum({int maxCount = 2000}) async {
    final permitted = await requestPermission();
    if (!permitted) {
      throw StateError('未获得相册权限');
    }
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      hasAll: true,
    );
    AssetPathEntity? screenshots;
    for (final path in paths) {
      final name = path.name.trim().toLowerCase();
      if (_screenshotNames.contains(name) ||
          _screenshotNames.contains(path.name.trim())) {
        screenshots = path;
        break;
      }
    }
    if (screenshots == null) {
      for (final path in paths) {
        final n = path.name.toLowerCase();
        if (n.contains('screenshot') || n.contains('截图') || n.contains('截屏')) {
          screenshots = path;
          break;
        }
      }
    }

    if (screenshots == null) {
      return const [];
    }
    final count = await screenshots.assetCountAsync;
    final take = count < maxCount ? count : maxCount;
    if (take <= 0) return const [];
    return screenshots.getAssetListRange(start: 0, end: take);
  }

  Future<List<AssetEntity>> loadRecentImages({int maxCount = 2000}) async {
    final permitted = await requestPermission();
    if (!permitted) {
      throw StateError('未获得相册权限');
    }
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      onlyAll: true,
    );
    if (paths.isEmpty) return const [];
    final all = paths.first;
    final count = await all.assetCountAsync;
    final take = count < maxCount ? count : maxCount;
    if (take <= 0) return const [];
    return all.getAssetListPaged(page: 0, size: take);
  }

  Future<MediaImage> toMediaImageWithAlbum(AssetEntity asset) async {
    return MediaImage(
      id: asset.id,
      title: (asset.title?.isNotEmpty ?? false)
          ? asset.title!
          : 'IMG_${asset.id}',
      albumName: '相册',
      createdAt: asset.createDateTime,
      width: asset.width,
      height: asset.height,
    );
  }

  Future<Uint8List?> thumbnailOf(AssetEntity asset) {
    return asset.thumbnailDataWithSize(const ThumbnailSize(200, 200));
  }

  Future<Uint8List?> thumbnailById(String assetId) async {
    final asset = await AssetEntity.fromId(assetId);
    if (asset == null) return null;
    return thumbnailOf(asset);
  }

  Future<File> materializeTemp(AssetEntity asset) async {
    final dir = await getTemporaryDirectory();
    final safeId = asset.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final out = File('${dir.path}/tuwen_$safeId.jpg');

    final origin = await asset.originFile;
    if (origin != null && await origin.exists()) {
      await origin.copy(out.path);
      return out;
    }

    final bytes = await asset.originBytes;
    if (bytes == null || bytes.isEmpty) {
      throw StateError('无法读取图片数据：${asset.id}');
    }
    await out.writeAsBytes(bytes, flush: true);
    return out;
  }
}
