## 2026-12-08

### 模块：ci（持续集成）

**变动类型：** 优化

**变动描述：**
- 背景：Actions Artifact 不会出现在仓库 Releases/Packages 侧栏，下载入口不明显
- 更新 `.github/workflows/android-apk.yml`：`main` 构建成功后自动创建 GitHub Release，并挂载重命名后的 APK
- Release tag 形如 `v1.0.0.<run_number>`，同时保留 Actions Artifact 备份

**影响范围：**
- CI：GitHub Actions `Android APK`
- 分发：GitHub Releases（仓库首页 Releases 可见）

**变动人：** Auto

### 模块：android（Release 构建）

**变动类型：** 修复

**变动描述：**
- 背景：GitHub Actions `Android APK` 首次构建在 `:app:minifyReleaseWithR8` 失败，R8 报缺失 Devanagari/Japanese/Korean TextRecognizer 可选类
- 新增 `android/app/proguard-rules.pro`，对未使用的 ML Kit 可选脚本包添加 `-dontwarn`
- `android/app/build.gradle.kts` release 构建挂载该 ProGuard 规则文件

**影响范围：**
- Android release APK / R8
- CI：GitHub Actions `Android APK`

**变动人：** Auto

### 模块：ci（持续集成）

**变动类型：** 新增

**变动描述：**
- 背景：仓库尚无 Android 打包流水线，需要在 GitHub Actions 自动产出可分发 APK
- 新增 `.github/workflows/android-apk.yml`：在 `main` 推送/PR 以及手动触发时，完成依赖安装、analyze、单测与 `flutter build apk --release`
- 构建产物上传为 Actions Artifact（保留 30 天）；当前 release 仍使用 debug 签名（与工程现有配置一致）

**影响范围：**
- CI：GitHub Actions `Android APK`
- 产物：`build/app/outputs/flutter-apk/app-release.apk`

**变动人：** Auto
