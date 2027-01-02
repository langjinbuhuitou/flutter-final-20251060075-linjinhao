# 🏠 Home Stocker · 家庭物品收纳助手

> 纯本地运行的家庭物品收纳与临期提醒 App：记录每件物品的位置与保质期，临期自动提醒，再也不用担心东西放过期、找不到。

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)](https://github.com/langjinbuhuitou/flutter-final-20251060075-linjinhao/releases)
[![Release](https://img.shields.io/badge/release-v1.0.0-brightgreen)](https://github.com/langjinbuhuitou/flutter-final-20251060075-linjinhao/releases)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

---

## 一、简介

**Home Stocker（家庭物品收纳助手）** 是一款帮助你「记录物品、定位收纳、管理保质期」的手机应用。

把物品拍照存档、标注它放在哪个房间哪个柜子哪一层，再记下到期日——剩下的交给它：临期自动提醒、按房间/分类快速查找、搬家时逐项核对。

**核心特点**

- 🔒 **纯本地**：零网络请求、零后端、零账号，数据全部存在手机里
- 🤖 **端侧 AI 识图**：拍照自动识别物品，离线可用，不依赖 Google 服务
- 🔔 **临期提醒**：已过期 / 7 天内 / 30 天内三级预警 + 每日定时通知
- 🗄️ **三级收纳**：房间 → 柜体 → 层，精准定位每一件东西
- 🌍 **多语言**：中文 / English / العربية（阿拉伯语自动 RTL 镜像）
- 🎨 **个性化**：深色模式 + 多套主题色随心切换

---

## 二、界面预览

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="首页"/>
  <img src="docs/screenshots/items.png" width="200" alt="物品列表"/>
  <img src="docs/screenshots/edit_item.png" width="200" alt="编辑物品"/>
  <img src="docs/screenshots/detail.png" width="200" alt="物品详情"/>
</p>
<p align="center">
  <img src="docs/screenshots/expiring.png" width="200" alt="临期专区"/>
  <img src="docs/screenshots/location.png" width="200" alt="位置管理"/>
  <img src="docs/screenshots/category.png" width="200" alt="分类管理"/>
  <img src="docs/screenshots/settings.png" width="200" alt="设置"/>
</p>
<p align="center">
  <img src="docs/screenshots/moving.png" width="200" alt="搬家模式"/>
  <img src="docs/screenshots/theme_blue.png" width="200" alt="主题色切换"/>
</p>

---

## 三、下载安装（仅 Android）

> 仅提供 **Android** 版本，无 iOS 版。安装包为**通用版**（同时包含 arm64-v8a / armeabi-v7a / x86_64 架构），约 87 MB（其中包含内置的离线识别模型），系统要求 **Android 5.0+**。

### 方式一：Releases 下载

1. 打开 [**Releases 页面**](https://github.com/langjinbuhuitou/flutter-final-20251060075-linjinhao/releases)
2. 下载最新版的 `app-release.apk`
3. 在手机上允许「安装未知来源应用」，点击 APK 安装即可

**APK 直链：** [app-release.apk (v1.0.0)](https://github.com/langjinbuhuitou/flutter-final-20251060075-linjinhao/releases/download/v1.0.0/app-release.apk)

### 方式二：扫码下载

用手机浏览器 / 相机扫描下方二维码，直接下载 APK：

<p align="center">
  <img src="docs/qrcode.png" width="220" alt="下载二维码"/>
</p>

> 源码见本仓库；APK 以 Release 附件形式发布，不包含在 git 历史中。

---

## 四、功能

| 模块 | 说明 |
|------|------|
| **物品管理** | 添加 / 编辑 / 删除，支持拍照、数量、标签、备注、购买日期与到期日期 |
| **AI 识图** | 拍照自动识别物品（Google ML Kit 基础模型，完全离线），自动填名称、匹配分类、推算到期日；识别结果附置信度，偏低时可手动修正 |
| **临期提醒** | 已过期 / 7 天内 / 30 天内三级预警卡片，每日定时本地通知，可自定义时间与提前量 |
| **位置管理** | 房间 → 柜体 → 层三级结构，逐级增删改，点击任意一层查看里面的物品 |
| **分类管理** | 默认提供 9 个分类，全部可增删改、长按拖拽排序，点击分类查看其下物品 |
| **物品列表** | 列表 / 网格切换、实时搜索、分类筛选，照片缩略图直显 |
| **个性化** | 深色模式、多主题色一键切换、多语言（中 / 英 / 阿 + RTL） |
| **数据管理** | 一键导出备份、导入恢复、清理存储 |
| **搬家模式** | 按房间逐项核对物品，搬家清点不遗漏 |

---

## 五、开发

### 技术栈

| 类别 | 选型 |
|------|------|
| 框架 | Flutter 3 · Material 3 |
| 状态管理 | Provider |
| 本地存储 | sqflite（SQLite）· shared_preferences |
| 图像识别 | google_mlkit_image_labeling（端侧，离线） |
| 图像处理 | image_picker · flutter_image_compress |
| 本地通知 | flutter_local_notifications · timezone |
| 国际化 | 自研 ARB 运行时加载（中 / 英 / 阿 + RTL） |

### 自行构建

```bash
# 1. 克隆仓库
git clone https://github.com/langjinbuhuitou/flutter-final-20251060075-linjinhao.git
cd flutter-final-20251060075-linjinhao

# 2. 安装依赖
flutter pub get

# 3. 运行（连接设备或模拟器）
flutter run

# 4. 打包 release（动态图标需关闭 tree-shake）
flutter build apk --release --no-tree-shake-icons
```

> ⚠️ 分类图标为运行时动态读取（非常量 `IconData`），打包 release 必须加 `--no-tree-shake-icons`，否则报 `Avoid non-constant invocations of IconData`。

### 目录结构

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

## 六、隐私

本应用**把隐私放在第一位**，你可以放心使用：

- **完全离线运行**：没有任何网络请求、没有后端服务器、不需要注册账号。
- **零数据收集**：不收集、不上传、不分享任何个人信息或使用数据；无广告、无埋点、无第三方统计。
- **数据只存在你的手机**：所有物品、照片、设置均保存在设备本地存储，卸载即删除（卸载前可用「导出数据」自行备份）。
- **权限最小化**，仅申请以下三项，且都可拒绝：

| 权限 | 用途 |
|------|------|
| 相机 | 给物品拍照、AI 识图 |
| 存储 / 照片 | 保存物品照片、导出与导入备份 |
| 通知 | 发送临期提醒 |

- **开源可审计**：全部源代码公开在本仓库，欢迎检查。
- AI 图像识别在**设备端**完成，照片不会上传到任何服务器。

---

## 📄 License

[MIT](LICENSE) © langjinbuhuitou

如果这个项目对你有帮助，欢迎 ⭐ Star 支持！
