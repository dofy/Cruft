<p align="center"><img src="Sources/Assets.xcassets/AppIcon.appiconset/icon_256.png" alt="Cruft icon" width="120" /></p>

<h1 align="center">Cruft</h1>

<p align="center"><strong>清走积累的杂物，为重要的事腾出空间。</strong></p>

<p align="center"><a href="README.md">English</a> · <strong>简体中文</strong> · <a href="README.zh-Hant.md">繁體中文</a><br />
<a href="https://github.com/dofy/Cruft">GitHub</a> · <a href="https://github.com/dofy/Cruft/issues">Issues</a></p>

<p align="center">
  <img src="https://img.shields.io/badge/Mac-Apple%20Silicon-536b83?style=flat-square" alt="Mac: Apple Silicon" />
  <img src="https://img.shields.io/badge/macOS-14%2B-253a4a?style=flat-square" alt="macOS 14 or later" />
  <img src="https://img.shields.io/badge/UI-SwiftUI-e27650?style=flat-square" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/cleanup-developer%20tools-607d75?style=flat-square" alt="Developer tool cleanup" />
  <img src="https://img.shields.io/badge/restore-history-8a7460?style=flat-square" alt="Restore history" />
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/clean-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="docs/images/clean-light.png" />
    <img src="docs/images/clean-light.png" alt="Cruft 空间测绘拼贴清理界面" width="900" />
  </picture>
</p>

[Cruft](https://cruft.phpz.org/zh-Hans/) 是一个小小的原生 **macOS 应用**，清掉开发机上堆出来的那些 *cruft*——Xcode DerivedData、
各工具链缓存（npm/pnpm/yarn、Cargo、Go、Gradle、Maven、pip、SwiftPM）、Docker 缓存、系统缓存、日志、
Homebrew/CocoaPods/gem 残留，以及废纸篓——外加项目构建产物、安装包、应用残留与背景 App 扫描器。
空间测绘拼贴界面、逐项体积估算、安全日常 / 深度释放预设，以及可恢复的废纸篓还原点。

## 它做什么

底部悬浮导航栏（或 `⌘1`–`⌘6`）切换六个页面：**清理**、**项目产物**、**安装包**、**应用清理**、**背景 App**、
**恢复历史**。

### 清理页

在按体积分级的拼贴画布上直接点选要运行的任务，或在顶部一键切换**安全日常**（仅包含可恢复 / 自动重建项）与
**深度释放**预设。命令行工具缺失（`brew`、`mas`、`pod`、`gem`、`pnpm`、`go`、`docker`）的任务会自动置灰；
工具链缓存色块只在对应缓存目录真的存在时才出现。

#### 更新 —— *默认关*

| 任务 | 执行 |
|------|------|
| Homebrew | `brew update` + `upgrade` + `upgrade --cask --greedy` |
| App Store 应用 | `mas upgrade` |

#### 开发缓存 —— *默认开（Maven 除外）*

| 任务 | 目标 |
|------|------|
| npm | `~/.npm/_cacache` |
| pnpm | `pnpm store prune` |
| yarn | `~/Library/Caches/Yarn` |
| Cargo | `~/.cargo/registry/{cache,src}` |
| Go | `go clean -cache -modcache`（modcache 只读，须经 `go` 删除） |
| Gradle | `~/.gradle/caches` |
| Maven | `~/.m2/repository` —— *默认关*（全量重新下载成本高） |
| pip | `~/Library/Caches/pip` |
| SwiftPM | `~/Library/Caches/org.swift.swiftpm` |

#### 清理 —— *默认安全日常*

| 任务 | 目标 |
|------|------|
| CocoaPods 缓存 | `pod cache clean --all` |
| Xcode | DerivedData、Archives、Products、无效模拟器、旧的 iOS DeviceSupport（保留最新）；*手动勾选，归档包含发布版调试符号* |
| 系统缓存 | `~/Library/Caches` |
| 应用日志 | `~/Library/Logs` |
| 废纸篓 | `~/.Trash` |
| Homebrew | `brew cleanup` |
| Ruby gem | `gem cleanup` |
| Docker | 构建缓存、悬挂镜像；已停止容器及未挂载 volume *手动勾选* |

启动使用安全日常，更新、Maven、清空废纸篓、Xcode、已停止 Docker 容器与未挂载 volume 默认不勾选。深度释放增加 Maven 和清空废纸篓，但 Xcode、已停止容器与未挂载 volume 仍需手动选择。停止容器的可写层数据会永久删除；Xcode 会将归档移入废纸篓并永久删除不可用模拟器。

### 项目产物页

扫描 `~/Works`、`~/Projects`、`~/Developer`（及自定义根目录）里的构建 / 依赖目录（`node_modules`、`.next`、
`dist`、`build`、`target`、`.build`、`venv`、`.venv`、`vendor`、`Pods`、`DerivedData`），
以二维「时间 × 体积」散点画布配合清单展示。最近 7 天动过的项目落在保护区内默认**不勾选**，免得把正在做的树误删。
勾选项进**废纸篓**（可恢复），不是硬删。

### 安装包页

扫描 `~/Downloads` 和 `~/Desktop` 里遗留的 `.dmg` / `.pkg`，以可视化卡片网格陈列。全部默认不勾选——逐个由你确认。
勾选项进**废纸篓**。

### 应用清理页

在行内双栏工作台扫描 `/Applications` 和 `~/Applications`，并实时将选中的应用与已知的用户级 Library 位置比对。
Bundle ID 精确匹配的默认勾选；仅名称匹配的作为低置信度候选列出、默认不勾选。应用本体与
确认过的关联文件一起进废纸篓。

Cruft 不安装特权 helper。管理员归属、受保护的应用会被报为失败，而不是触发提权删除。

### 背景 App 页

解析系统 `sfltool dumpbtm` 数据，顶部展示 4 项概览指标，下方以三栏泳道（**登录项**、**后台代理**、**系统守护进程**）
分类呈现，并标出主应用已卸载的孤立项。

### 恢复历史

文件型清理、项目产物、安装包与应用清理会把原路径和废纸篓路径存进
`~/Library/Application Support/Cruft/deletion-history.json`，以带留存率圆环的恢复金库呈现。
只要文件还在废纸篓里，整批就能恢复。原位置已有的文件永不覆盖。

命令型任务（`brew`、各包管理器命令、`simctl`、Docker prune）和清空废纸篓仍然不可恢复。

## 界面

- **空间测绘拼贴画布** —— 浅色暖纸 / 深色暖石板底色与 12 色磨砂亚克力调色板，顶部整合磁盘水平仪（实时预览释放后可用空间），底部悬浮导航栏与上下文操作胶囊。
- **体积估算与重新扫描** —— 每个可清理目录后台自动计算当前占用（自动去重硬链接），清理后自动重算，也可随时点 `↻` 或按 `⌘R` 重新扫描。
- **安全日常 / 深度释放预设** —— 顶部栏一键在日常可恢复清理与深度清理之间切换。
- **逐项详情** —— 每个色块的 ⓘ 按钮弹出该任务具体触碰的路径 / 命令。
- **常用快捷键** —— `⌘1`–`⌘6` 切换页面，`⌘R` 刷新 / 重新扫描，`⌘L` 展开收起运行日志，`⌘F` 聚焦搜索，`⌘Return` 触发主操作。
- **上滑日志抽屉** —— 底部上滑控制台（默认折叠、运行时自动展开）实时输出任务日志。
- **确认闸门与操作日志** —— 每次清理都要确认并说明可恢复性，运行记录追加到 `~/Library/Logs/Cruft/operations.log`（时间戳、释放字节、任务）。
- **统一权限闸门** —— 启动时检查完全磁盘访问，且不枚举清理目录。未授权前扫描与清理都停在一个应用内提示后面。

## 界面多语言

界面提供 English、简体中文、繁體中文，跟随系统语言。App 内没有语言选择器——请在
「系统设置 → 通用 → 语言与地区」里针对单个 App 设置。

- 源语言是 `en`，Swift 代码里的每个 `defaultValue` 都是英文。
- 文案放在 `Sources/Localizable.xcstrings`；完全磁盘访问与各目录的权限说明放在
  `Sources/InfoPlist.xcstrings`（英文基准来自 `project.yml` 里的 `INFOPLIST_KEY_*`）。
- `./Scripts/check-localization.sh`（也是 CI 的一步）会在缺 key、缺译文、有孤儿条目，或
  Swift 里硬编码中文时失败。
- 同时当 `Identifiable.id` 用的枚举 rawValue（`CleanupCategory`、`AppMatchConfidence`）
  是稳定的 ASCII 标识，不是界面文案。
- `deletion-history.json` 除文案外还存 **key**（`titleKey`、`taskKeys`），所以一种语言下
  写的恢复点，换语言后照样能按当前语言渲染。这个改动之前写的记录没有 key，回落到当时
  存下来的文案。
- `~/Library/Logs/Cruft/operations.log` 是诊断日志，格式固定为英文，不随界面语言变。

## 安全性

- 清理页的文件型删除经 Swift `FileManager` 移到废纸篓；单个受保护文件被跳过，不中断整次运行。
- 扫描页的删除（项目产物、安装包）经 `trashItem` 移到**废纸篓**，清空废纸篓前都可恢复。
- 清理目标限于用户自有位置（`~/Library/...`、`~/.Trash`、用户目录下的缓存）。应用清理页还可以
  移动你显式选中的 `/Applications` 里的应用本体；它绝不扫描或删除 `/Library`、`/System`
  这类大范围系统目录。
- Cruft 申请**完全磁盘访问**，因为 macOS 对应用数据、日志、下载、桌面和废纸篓分别保护。
  这个权限由 macOS 管理；权限检查通过前，Cruft 不会扫描这些位置。
- 应用**不沙盒** —— 它需要调用 `brew`/`mas`/`pod`/`gem`/`go`/`pnpm`/`xcrun`，并删除你用户目录里的缓存文件。

## 构建与运行

需要 Xcode 16+ 和 [xcodegen](https://github.com/yonaskolb/XcodeGen)
（`brew install xcodegen`）。改过 `project.yml` 之后重新生成入库的 `.xcodeproj`。

```bash
xcodegen generate                # 重新生成 Cruft.xcodeproj
open Cruft.xcodeproj             # 然后在 Xcode 里 Run（⌘R）
```

或者从命令行：

```bash
xcodebuild -project Cruft.xcodeproj -scheme Cruft -configuration Release build
```

测试与本地化门禁：

```bash
xcodebuild test -project Cruft.xcodeproj -scheme Cruft \
  -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO
./Scripts/check-localization.sh
```

把构建装进 `/Applications`：

```bash
./Scripts/install-local.sh
```

请用这个脚本，不要自己拷贝构建产物。`project.yml` 走 ad-hoc 签名，而 TCC 只能把 ad-hoc
签名钉在二进制的 cdhash 上，所以应用一重新构建，完全磁盘访问授权就会静默失效——开关看着
还开着，应用却报告没有文件访问权限。脚本用自签的 `Cruft Local Development` 证书签名
（首次运行时在登录钥匙串里创建），TCC 钉的是这个证书，授权就能跨重新构建存活。

## 项目结构

```
Sources/
├── CruftApp.swift          # @main App 入口、窗口尺寸与全局快捷键
├── ContentView.swift       # 统一顶栏、磁盘水平仪、底部悬浮 Dock 与操作胶囊
├── FeatureViews.swift      # 拼贴清理 / 散点产物 / 安装包 / 应用工作台 / 背景泳道 / 恢复金库
├── RowViews.swift          # 拼贴色块、紧凑芯片、扫描 / 应用 / BTM / 恢复卡片与详情弹窗
├── DesignSystem.swift      # 12 色 OKLCH 磨砂亚克力调色板、表面、圆环与按钮样式
├── FolderAccess.swift      # 完全磁盘访问探测、提示与设置跳转
├── AppCleaner.swift        # 已安装应用与保守的关联文件扫描
├── DeletionHistory.swift   # 持久化的可恢复批次与恢复逻辑
├── CleanerViewModel.swift  # @MainActor 状态 + 运行循环 + 历史
├── CleanerEngine.swift     # 把每个任务映射到 shell / 文件操作
├── Scanner.swift           # 项目产物 + 安装包扫描器，ScanViewModel
├── Shell.swift             # Process 运行器 + FileManager 清理 + moveToTrash
├── Models.swift            # CleanupKind / CleanupItem
├── Localizable.xcstrings   # 界面文案，en（源）+ zh-Hans + zh-Hant
├── InfoPlist.xcstrings     # 各项权限说明的本地化
└── Assets.xcassets/        # 应用图标
Tests/CruftTests.swift      # 匹配、路径守卫与恢复测试
Scripts/check-localization.sh  # 字符串目录门禁（CI 也跑）
project.yml                 # xcodegen 规格
```

## License

MIT，见 [LICENSE](./LICENSE)。
