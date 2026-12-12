# ALL LIVE · 技术服务报价

Flutter 3.47.1 / Dart 3.13.1。独立工程，不依赖调音台控制项目。

燕麦米、奶油色、杏橙与暖炭灰搭配的界面，包含合作首页、ABC 标准服务、建筑声学与扩声系统全案设计、标杆合作、客户报价工作台，以及带中文字体的 A4 PDF。

## 使用

```sh
flutter pub get
flutter run -d chrome --web-port 8318
flutter run -d macos
```

默认启动与构建均为面向客户的展示版：只有现场体验、服务方案和共创项目，不显示报价管理、设置或编辑入口，也不读取本地报价库。

内部报价工具保留为独立构建选项：`flutter run -d chrome --dart-define=PUBLIC_SHOWCASE=false`。该版本可保存、修改、复制客户报价和导入导出备份，不应作为客户展示安装包分发。

- B（¥6,800）、C（¥12,800 起）和全案设计均包含 3D 声学模拟。
- 全案设计 ¥30,000 起为**设计及全程技术跟进服务费**；设备、材料及施工另报。
- 未确认优惠不参与金额计算，也不进入客户展示或 PDF。
- 修改服务范围不会按未定义的单价自动调整价格；需显式确认调整后的总价。
- PDF 包含客户、项目、修订号、有效期、约定服务、已确认优惠和对外说明，不含内部备注或评估记录。

## 数据边界

手机和电脑使用应用私有目录内的 Sembast 数据库；网页使用当前站点的 IndexedDB。保存使用事务和修订检查，旧窗口不能覆盖新版本。读取失败会显示错误，不会悄悄重建空数据库。

数据**不会自动跨设备同步**。在“我的报价”导出 JSON 备份后，可在另一设备导入。备份包含内部备注，仅供自己保管。导入创建新报价副本，不覆盖已有数据。清理浏览器站点数据或卸载应用会移除本地数据，请先备份。

正式应用与静态网页均不内置客户报价、底价、账号密钥或内部备注。客户展示模式是本地展示状态，不是服务端鉴权。若日后建立多人共享的在线报价库，必须增加账号和服务端数据权限。

## PDF

在客户报价或标准方案中打开 PDF 预览，可保存、分享或打印。字体随应用打包；PDF 使用矢量文字并自动分页，生成不依赖在线字体服务。网页预览所需的 PDF.js 也随包提供，其 Apache 2.0 许可位于 `web/pdfjs/LICENSE`。客户下载的是服务内容与参考费用说明，不出现空白客户信息或内部修订号；确认服务范围后，内部工具生成客户专属正式报价。

## GitHub Pages

将本目录作为独立仓库上传。不要把上级工作区或其他业务工程提交进去。在仓库 Settings → Pages → Source 选择 GitHub Actions，推送到 main 即会运行 `.github/workflows/pages.yml`。

默认发布**客户展示版**（`PUBLIC_SHOWCASE=true`）：不打开本地报价库，不显示编辑或备份入口。公开 Pages 工作流固定构建客户展示版。内部工作台仅用于单独的本地构建，不通过此工作流发布。

工作流从 Pages 配置读取子路径，支持 `https://用户.github.io/仓库名/`。未使用服务器重写路由。发布更新不包含本地报价数据，也不会主动清除报价库。

```sh
# 内部工作台网页版（默认构建为客户展示版）
flutter build web --release --no-web-resources-cdn --dart-define=PUBLIC_SHOWCASE=false
# 对外展示版，替换实际仓库名
flutter build web --release --no-web-resources-cdn --base-href /仓库名/ --dart-define=PUBLIC_SHOWCASE=true
```

已于 2026-12-12 发布客户展示版。

- 网页：https://erosiris11050518-afk.github.io/all-live-quotation/
- 仓库：https://github.com/erosiris11050518-afk/all-live-quotation
- Android ARM64 安装包：https://github.com/erosiris11050518-afk/all-live-quotation/releases/download/v0.1.0/ALL-LIVE-v0.1.0-arm64.apk

Android v0.1.0 使用测试签名的 Release 构建，约 26 MB，已在 vivo V2301A 安装并启动验证。推送 main 后，GitHub Actions 自动测试并更新客户网页；APK 需要重新构建安装。

## 安装版

```sh
flutter build macos --release
flutter build apk --debug
flutter build windows --release   # 在 Windows 上运行
flutter build ios --release --no-codesign  # 仅构建检查；安装分发需 Apple 签名
```

`.github/workflows/native.yml` 可手动构建 macOS、Windows 与 Android 测试包。Android 测试包使用调试签名，正式发布前需配置自己的签名。iPhone/iPad 安装分发需配置开发者团队及描述文件。macOS 对外分发还需按发行渠道签名、公证。

## 配置与验证

所有服务与品牌文案在 `assets/catalog.json`，色彩在 `lib/theme.dart`。工作台设置可以覆盖新建报价的默认价格，不会改写旧报价。

```sh
dart analyze --fatal-infos
flutter test
```

若本机代理拦截测试回环连接：

```sh
NO_PROXY=localhost,127.0.0.1,::1 no_proxy=localhost,127.0.0.1,::1 flutter test
```

测试覆盖精确金额、优惠边界、保存/读取/修订冲突、备份导入原子性、客户信息隔离、移动端布局以及中文 PDF 与长文分页。PDF 测试文件输出到 `build/pdf-verification/`。

## 素材

Logo 和舞台图来自本次提供的参考资料；舞台图在界面中标记为氛围参考，并非实际交付案例。Noto Sans SC 为 Google Fonts / SIL Open Font License，许可位于 `assets/fonts/OFL.txt`；随包字体由公开可变字体的 400 字重生成。

参考：[Flutter Web 部署](https://docs.flutter.dev/deployment/web)、[Sembast Web](https://pub.dev/packages/sembast_web)、[PDF/Printing](https://pub.dev/packages/printing)、[字体来源](https://github.com/google/fonts/tree/main/ofl/notosanssc)。
