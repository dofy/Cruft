<p align="center"><img src="Sources/Assets.xcassets/AppIcon.appiconset/icon_256.png" alt="Cruft icon" width="120" /></p>

<h1 align="center">Cruft</h1>

<p align="center"><strong>清走累積的雜物，為重要的事騰出空間。</strong></p>

<p align="center"><a href="README.md">English</a> · <a href="README.zh-Hans.md">简体中文</a> · <strong>繁體中文</strong><br />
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
    <img src="docs/images/clean-light.png" alt="Cruft 空間測繪拼貼清理介面" width="900" />
  </picture>
</p>

[Cruft](https://cruft.phpz.org/zh-Hant/) 是一個小小的原生 **macOS App**，清掉開發機上堆出來的那些 *cruft* —— Xcode DerivedData、
各工具鏈快取（npm/pnpm/yarn、Cargo、Go、Gradle、Maven、pip、SwiftPM）、Docker 快取、系統快取、記錄、
Homebrew/CocoaPods/gem 殘留，以及垃圾桶 —— 再加專案建置產物、安裝檔、App 殘留與背景 App 掃描器。
空間測繪拼貼介面、逐項體積估算、安全日常／深度釋放預設，以及可還原的垃圾桶還原點。

## 它做什麼

底部懸浮導覽列（或 `⌘1`–`⌘6`）切換六個頁面：**清理**、**專案產物**、**安裝檔**、**App 清理**、**背景 App**、
**還原記錄**。

### 清理頁

在依體積分級的拼貼畫布上直接點選要執行的任務，或在頂部一鍵切換**安全日常**（僅包含可還原／自動重建項目）與
**深度釋放**預設。指令列工具缺失（`brew`、`mas`、`pod`、`gem`、`pnpm`、`go`、`docker`）的任務會自動變灰；
工具鏈快取色塊只在對應快取目錄真的存在時才出現。

#### 更新 —— *預設關*

| 任務 | 執行 |
|------|------|
| Homebrew | `brew update` + `upgrade` + `upgrade --cask --greedy` |
| App Store 的 App | `mas upgrade` |

#### 開發快取 —— *預設開（Maven 除外）*

| 任務 | 目標 |
|------|------|
| npm | `~/.npm/_cacache` |
| pnpm | `pnpm store prune` |
| yarn | `~/Library/Caches/Yarn` |
| Cargo | `~/.cargo/registry/{cache,src}` |
| Go | `go clean -cache -modcache`（modcache 是唯讀的，必須經由 `go` 刪除） |
| Gradle | `~/.gradle/caches` |
| Maven | `~/.m2/repository` —— *預設關*（全量重新下載成本高） |
| pip | `~/Library/Caches/pip` |
| SwiftPM | `~/Library/Caches/org.swift.swiftpm` |

#### 清理 —— *預設安全日常*

| 任務 | 目標 |
|------|------|
| CocoaPods 快取 | `pod cache clean --all` |
| Xcode | DerivedData、Archives、Products、無效的模擬器、舊的 iOS DeviceSupport（保留最新）；*手動勾選，封存檔包含發佈版除錯符號* |
| 系統快取 | `~/Library/Caches` |
| App 記錄 | `~/Library/Logs` |
| 垃圾桶 | `~/.Trash` |
| Homebrew | `brew cleanup` |
| Ruby gem | `gem cleanup` |
| Docker | 建置快取、懸空映像檔；已停止容器及未掛載 volume *手動勾選* |

啟動使用安全日常，更新、Maven、清空垃圾桶、Xcode、已停止 Docker 容器與未掛載 volume 預設不勾選。深度釋放加入 Maven 與清空垃圾桶，但 Xcode、已停止容器及未掛載 volume 仍需手動選取。停止容器的可寫層資料會永久刪除；Xcode 會將封存檔移入垃圾桶並永久刪除無法使用的模擬器。

### 專案產物頁

掃描 `~/Works`、`~/Projects`、`~/Developer`（及自訂根目錄）裡的建置／依賴目錄（`node_modules`、`.next`、
`dist`、`build`、`target`、`.build`、`venv`、`.venv`、`vendor`、`Pods`、`DerivedData`），
以二維「時間 × 體積」散點畫布搭配清單呈現。最近 7 天動過的專案落在保護區內預設**不勾選**，免得把正在做的樹誤刪。
勾選的項目進**垃圾桶**（可還原），不是硬刪。

### 安裝檔頁

掃描 `~/Downloads` 和 `~/Desktop` 裡留下的 `.dmg` / `.pkg`，以視覺化卡片網格呈現。全部預設不勾選 —— 逐個由你確認。
勾選的項目進**垃圾桶**。

### App 清理頁

在行內雙欄工作台掃描 `/Applications` 和 `~/Applications`，並即時把選中的 App 與已知的使用者層級 Library 位置
比對。Bundle ID 精確相符的預設勾選；只有名稱相符的列為低信心候選、預設不勾選。App 本體
與確認過的關聯檔案會一起進垃圾桶。

Cruft 不安裝特權 helper。管理者擁有、受保護的 App 會被回報為失敗，而不是觸發提權刪除。

### 背景 App 頁

解析系統 `sfltool dumpbtm` 資料，頂部呈現 4 項概覽指標，下方以三欄泳道（**登入項目**、**背景代理**、**系統守護程式**）
分類顯示，並標示主 App 已移除的孤立項目。

### 還原記錄

檔案型清理、專案產物、安裝檔與 App 清理會把原路徑和垃圾桶路徑存進
`~/Library/Application Support/Cruft/deletion-history.json`，以附帶留存率圓環的還原金庫呈現。
只要檔案還在垃圾桶裡，整批就能還原。原位置已有的檔案永不覆蓋。

指令型任務（`brew`、各套件管理器指令、`simctl`、Docker prune）和清空垃圾桶仍然無法還原。

## 介面

- **空間測繪拼貼畫布** —— 淺色暖紙／深色暖石板底色與 12 色霧面壓克力調色盤，頂部整合磁碟水平儀（即時預覽釋出後可用空間），底部懸浮導覽列與情境操作膠囊。
- **體積估算與重新掃描** —— 每個可清理目錄在背景自動計算目前佔用（自動去重硬連結），清理後自動重算，也可隨時點 `↻` 或按 `⌘R` 重新掃描。
- **安全日常／深度釋放預設** —— 頂部列一鍵在日常可還原清理與深度清理之間切換。
- **逐項細節** —— 每個色塊的 ⓘ 按鈕會彈出該任務具體會碰到的路徑／指令。
- **常用快速鍵** —— `⌘1`–`⌘6` 切換頁面，`⌘R` 重新整理／掃描，`⌘L` 展開收合執行記錄，`⌘F` 聚焦搜尋，`⌘Return` 觸發主要動作。
- **上滑記錄抽屜** —— 底部上滑主控台（預設折疊、執行時自動展開）即時輸出任務記錄。
- **確認閘門與操作記錄** —— 每次清理都要確認並說明可還原性，執行記錄追加到 `~/Library/Logs/Cruft/operations.log`（時間戳、釋出位元組、任務）。
- **統一權限閘門** —— 啟動時檢查完全取用磁碟，而且不會枚舉任何目錄。授權之前，掃描與清理都停在一個 App 內提示後面。

## 介面多語言

介面提供 English、简体中文、繁體中文，跟隨系統語言。App 內沒有語言選擇器 —— 請在
「系統設定 → 一般 → 語言與地區」裡針對單一 App 設定。

- 源語言是 `en`，Swift 程式碼裡的每個 `defaultValue` 都是英文。
- 文案放在 `Sources/Localizable.xcstrings`；完全取用磁碟與各資料夾的權限說明放在
  `Sources/InfoPlist.xcstrings`（英文基準來自 `project.yml` 裡的 `INFOPLIST_KEY_*`）。
- `./Scripts/check-localization.sh`（也是 CI 的一步）會在缺 key、缺譯文、有孤兒條目，或
  Swift 裡硬編碼中文時失敗。
- 同時當 `Identifiable.id` 用的列舉 rawValue（`CleanupCategory`、`AppMatchConfidence`）
  是穩定的 ASCII 識別碼，不是介面文案。
- `deletion-history.json` 除了文案還存 **key**（`titleKey`、`taskKeys`），所以在一種語言下
  寫的還原點，換語言之後照樣能用當前語言呈現。這個改動之前寫的記錄沒有 key，會回落到當時
  存下來的文案。
- `~/Library/Logs/Cruft/operations.log` 是診斷記錄，格式固定為英文，不隨介面語言變。

## 安全性

- 清理頁的檔案型刪除經 Swift `FileManager` 移到垃圾桶；單一受保護的檔案會被略過，不會中斷整次執行。
- 掃描頁的刪除（專案產物、安裝檔）經 `trashItem` 移到**垃圾桶**，清空垃圾桶之前都能還原。
- 清理目標限於使用者自己的位置（`~/Library/...`、`~/.Trash`、個人資料夾下的快取）。App 清理頁
  另外可以移動你明確選中的 `/Applications` 裡的 App 本體；它絕不掃描或刪除 `/Library`、
  `/System` 這類大範圍系統目錄。
- Cruft 申請**完全取用磁碟**，因為 macOS 對 App 資料、記錄、下載、桌面和垃圾桶分別保護。
  這個權限由 macOS 管理；權限檢查通過之前，Cruft 不會掃描這些位置。
- App **不在沙盒中** —— 它需要呼叫 `brew`/`mas`/`pod`/`gem`/`go`/`pnpm`/`xcrun`，並刪除你個人資料夾裡的快取檔案。

## 建置與執行

需要 Xcode 16+ 和 [xcodegen](https://github.com/yonaskolb/XcodeGen)
（`brew install xcodegen`）。改過 `project.yml` 之後要重新產生入庫的 `.xcodeproj`。

```bash
xcodegen generate                # 重新產生 Cruft.xcodeproj
open Cruft.xcodeproj             # 然後在 Xcode 裡 Run（⌘R）
```

或者從指令列：

```bash
xcodebuild -project Cruft.xcodeproj -scheme Cruft -configuration Release build
```

測試與本機化門禁：

```bash
xcodebuild test -project Cruft.xcodeproj -scheme Cruft \
  -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO
./Scripts/check-localization.sh
```

把建置結果安裝到 `/Applications`：

```bash
./Scripts/install-local.sh
```

請用這個腳本，不要自己複製建置產物。`project.yml` 走 ad-hoc 簽章，而 TCC 只能把 ad-hoc
簽章釘在二進位檔的 cdhash 上，所以 App 一重新建置，完全取用磁碟的授權就會靜默失效 ——
開關看起來還開著，App 卻回報沒有檔案取用權限。腳本用自簽的 `Cruft Local Development`
憑證簽章（首次執行時在登入鑰匙串裡建立），TCC 釘的是這張憑證，授權就能跨重新建置存活。

## 專案結構

```
Sources/
├── CruftApp.swift          # @main App 入口、視窗尺寸與全域快速鍵
├── ContentView.swift       # 統一頂欄、磁碟水平儀、底部懸浮 Dock 與操作膠囊
├── FeatureViews.swift      # 拼貼清理／散點產物／安裝檔／App 工作台／背景泳道／還原金庫
├── RowViews.swift          # 拼貼色塊、緊湊晶片、掃描／App／BTM／還原卡片與細節彈窗
├── DesignSystem.swift      # 12 色 OKLCH 霧面壓克力調色盤、表面、圓環與按鈕樣式
├── FolderAccess.swift      # 完全取用磁碟偵測、提示與設定跳轉
├── AppCleaner.swift        # 已安裝 App 與保守的關聯檔案掃描
├── DeletionHistory.swift   # 持久化的可還原批次與還原邏輯
├── CleanerViewModel.swift  # @MainActor 狀態 + 執行迴圈 + 記錄
├── CleanerEngine.swift     # 把每個任務對映到 shell／檔案操作
├── Scanner.swift           # 專案產物 + 安裝檔掃描器，ScanViewModel
├── Shell.swift             # Process 執行器 + FileManager 清理 + moveToTrash
├── Models.swift            # CleanupKind / CleanupItem
├── Localizable.xcstrings   # 介面文案，en（源）+ zh-Hans + zh-Hant
├── InfoPlist.xcstrings     # 各項權限說明的本機化
└── Assets.xcassets/        # App 圖像
Tests/CruftTests.swift      # 比對、路徑守衛與還原測試
Scripts/check-localization.sh  # 字串目錄門禁（CI 也會跑）
project.yml                 # xcodegen 規格
```

## License

MIT，見 [LICENSE](./LICENSE)。
