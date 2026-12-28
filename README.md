# 🏠 Home Stocker · 家庭物品收纳助手

> 纯本地运行的家庭物品收纳与临期提醒 App：记录每件物品的位置与保质期，临期自动提醒，再也不用担心东西放过期、找不到。

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)](https://github.com/langjinbuhuitou/home-stocker/releases)
[![Release](https://img.shields.io/badge/release-v1.0.0-brightgreen)](https://github.com/langjinbuhuitou/home-stocker/releases)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**中文 / English / العربية（自动 RTL） · Material 3 · 端侧 AI 识图 · 无需联网、无需注册**

---

## 📱 界面预览

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="首页"/>
  <img src="docs/screenshots/detail.png" width="200" alt="物品详情"/>
  <img src="docs/screenshots/category.png" width="200" alt="分类管理"/>
  <img src="docs/screenshots/location.png" width="200" alt="位置管理"/>
</p>
<p align="center">
  <img src="docs/screenshots/settings.png" width="200" alt="设置"/>
  <img src="docs/screenshots/theme_blue.png" width="200" alt="主题色切换"/>
</p>

---

## ⬇️ 下载安装（仅 Android）

> 目前仅提供 **Android** 版本，无 iOS 版。安装包为 **arm64** 架构（适配绝大多数近年的安卓手机），系统要求 **Android 5.0+**。

### 方式一：Releases 下载

1. 打开 [**Releases 页面**](https://github.com/langjinbuhuitou/home-stocker/releases)
2. 下载最新版的 `app-release.apk`
3. 在手机上允许「安装未知来源应用」，点击 APK 安装即可

**APK 直链：** [app-release.apk (v1.0.0)](https://github.com/langjinbuhuitou/home-stocker/releases/download/v1.0.0/app-release.apk)

### 方式二：扫码下载

用手机浏览器 / 相机扫描下方二维码，直接下载 APK：

<p align="center">
  <img src="docs/qrcode.png" width="220" alt="下载二维码"/>
</p>

> 源码见本仓库；APK 以 Release 附件形式发布，不包含在 git 历史中。

---

## ✨ 功能介绍

- **物品管理**：添加 / 编辑 / 删除物品，支持拍照、数量、标签、备注、购买日期与到期日期。
- **端侧 AI 识图**：拍照自动识别物品（Google ML Kit，模型内置、无需联网、无 GMS 也可用），自动填入名称、匹配分类并推算到期日。
- **临期提醒**：已过期 / 7 天内 / 30 天内三级预警卡片，每日定时本地通知，可自定义提醒时间与提前量。
- **位置管理**：房间 → 柜体 → 层 三级结构，逐级新增 / 编辑 / 删除，点击任意一层即可查看里面放了什么。
- **分类管理**：内置 9 大分类，全部可增删改、长按拖拽排序，点击分类查看其下所有物品。
- **物品列表**：列表 / 网格切换、实时搜索、分类筛选，照片缩略图直显。
- **主题个性化**：深色模式、多套主题色一键切换、多语言（中 / 英 / 阿，阿拉伯语自动 RTL 镜像）。
- **数据管理**：一键导出备份、导入恢复、清理存储。
- **搬家模式**：按房间逐项核对物品，搬家清点不遗漏。

---

## 🛠 技术栈

| 类别 | 选型 |
|------|------|
| 框架 | Flutter 3 · Material 3 |
| 状态管理 | Provider |
| 本地存储 | sqflite（SQLite）· shared_preferences |
| 图像识别 | google_mlkit_image_labeling（端侧，离线） |
| 图像处理 | image_picker · flutter_image_compress |
| 本地通知 | flutter_local_notifications · timezone |
| 国际化 | 自研 ARB 运行时加载（中 / 英 / 阿 + RTL） |

**纯本地、零网络请求、零后端**，数据全部保存在手机本地。

---

## 🔨 自行构建

```bash
# 1. 克隆仓库
git clone https://github.com/langjinbuhuitou/home-stocker.git
cd home-stocker

# 2. 安装依赖
flutter pub get

# 3. 运行（连接设备或模拟器）
flutter run

# 4. 打包 release（动态图标需关闭 tree-shake）
flutter build apk --release --no-tree-shake-icons
```

> ⚠️ 因为分类图标是运行时动态读取的（非常量 `IconData`），打包 release 时必须加 `--no-tree-shake-icons`，否则会报 `Avoid non-constant invocations of IconData`。

---

## 📂 目录结构

```
lib/
├── ai/            # 端侧 AI 图像识别
├── db/            # SQLite 数据库与 DAO
├── models/        # 物品 / 分类 / 位置 数据模型
├── providers/     # 状态管理
├── pages/         # 首页 / 物品 / 临期 / 位置 / 分类 / 设置 / 搬家
├── l10n/          # 国际化（运行时加载 ARB）
└── utils/         # 主题 / 通知 / 图片 / 备份
assets/l10n/       # 三语言词条
docs/              # 预览截图与下载二维码
```

---

## 📄 License

[MIT](LICENSE) © langjinbuhuitou

---

如果这个项目对你有帮助，欢迎 ⭐ Star 支持！
