# 图文搜（tuwen_search）

本机 OCR，用你记得的字搜索相册/截图里的图片。**0 上传、无云端 API。**

对照 Python：`../search_images.py`  
需求：`../docs/PRD-flutter-tuwen-search.md`

## 功能（v1）

- 自建选图页：全选 / 反选 / 清空（最近图或截图相册）
- **先建立索引**（本机 OCR 写入 sqflite），**再搜索索引**（不再 OCR）
- 端侧 OCR（ML Kit 中英）；已索引可跳过，可强制重建
- 关键词子串匹配（规范化空白/全半角/大小写；任一或全部命中）
- 命中列表、详情、CSV 分享导出

## 运行

```sh
export PATH="$HOME/flutter/bin:$PATH"
cd tuwen_search
flutter pub get
flutter run -d <deviceId>
```

真机需要相册权限。Android `minSdk 26`，applicationId `app.tuwen.search`。

## 测试

```sh
flutter test test/text_normalize_test.dart
```
