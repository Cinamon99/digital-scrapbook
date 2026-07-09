# 电子手帐 (Digital Scrapbook)

> ⚠️**非常非常不推荐使用！！最近懒得修改了**
>
> **简陋版 / Rough Version** — 目前 UI 设计尚未打磨，功能实现为主，界面美观度待优化。
> This is an early-stage version. The UI has NOT been polished. Functionality first, aesthetics later.

---

一款完全离线、本地运行的安卓电子手帐 App。可以拍照/上传票据、添加文字、自由排版，生成手帐页面，支持笔记本翻页浏览。

## ✨ 已实现功能

- 📒 **笔记本管理** — 创建多本手帐本，8 种封面设计（皮革/花卉/圆点/条纹/格纹等）
- 📷 **图片上传** — 拍照或从相册选择（小票、机票、票据等），带白边和投影效果
- ✏️ **文字记录** — 添加文本框，支持字体大小/颜色/加粗/斜体
- 🎨 **手动排版** — 拖动元素自由定位，缩放图片，随机微旋转模拟真实拼贴感
- 🏷️ **装饰元素** — 胶带条（washi tape）、12 种贴纸图标
- 🔧 **自动排版** — 一键网格/瀑布流排列
- 📖 **翻页浏览** — 3D 翻页动画、书脊阴影、页堆展示
- 🎭 **页面纸张** — 6 种背景色（奶油纸/牛皮纸/纯白/淡粉/薄荷绿/淡蓝）
- 📴 **完全离线** — 无需网络，数据存本地 JSON 文件

## 🚀 快速开始

### 环境要求

- Flutter SDK >= 3.12
- Android Studio 或 VS Code
- Android 设备/模拟器

### 运行

```bash
cd digital_scrapbook
flutter pub get
flutter run
```

### 构建 APK

```bash
flutter build apk --release
# APK 输出: build/app/outputs/flutter-apk/app-release.apk
```

### Web 预览

```bash
flutter run -d chrome
```

## 📂 项目结构

```
lib/
├── main.dart                  # 入口
├── theme/
│   └── app_theme.dart         # 配色/纹理/封面设计/贴纸预设
├── models/
│   ├── notebook.dart          # 笔记本 & 页面数据模型
│   └── page_element.dart      # 页面元素（图片/文字）
├── services/
│   └── storage_service.dart   # JSON 本地存储
└── screens/
    ├── home_screen.dart       # 首页 - 笔记本列表
    ├── notebook_screen.dart   # 笔记本浏览（翻页动画）
    └── editor_screen.dart     # 页面编辑器
```

## 🎨 设计参考

功能参考了以下产品：
- **Paper by WeTransfer** — 电子日志、翻页浏览
- **Zinnia** — 拼贴手帐、装饰元素
- **FlipMemo** — 翻页手帐制作

视觉实现为自主开发，未直接复制任何产品的 UI。

## 🗺️ TODO / 待优化

- [ ] UI 精装修（间距、字体层级、交互动效）
- [ ] 更多封面和纸张模板
- [ ] 手写涂鸦功能
- [ ] 页面模板系统
- [ ] 导出为 PDF/图片
- [ ] iCloud/本地备份
- [ ] 搜索和标签

## 📄 License

MIT License — 详见 [LICENSE](./LICENSE)
