import SwiftUI

@MainActor
final class CleanerViewModel: ObservableObject {
    @Published var items: [CleanupItem]
    @Published var isRunning = false
    @Published var log = ""
    @Published var freeSpace: Int64 = FileCleaner.freeBytes()
    @Published var totalSpace: Int64 = FileCleaner.totalBytes()
    @Published var freedBytes: Int64 = 0
    @Published var movedToTrashBytes: Int64 = 0
    @Published var currentTask = ""
    @Published var progress: Double = 0
    @Published var finished = false
    @Published var sizes: [String: Int64] = [:] // kind.id -> 估算字节
    @Published var isEstimating = false
    @Published private(set) var hasFolderAccess = false
    private var estimateGeneration = 0

    enum SizeState {
        case none          // 不可估算（工具类命令）
        case computing     // 计算中
        case known(Int64)  // 已知体积
    }

    init(toolExists: (String) -> Bool = Shell.toolExists) {
        items = CleanupKind.allCases.map { kind in
            let available: Bool
            if let tool = kind.requiredTool {
                available = toolExists(tool)
            } else {
                // 启动阶段不探测目录；获得 FDA 后再刷新真实可用状态。
                available = true
            }
            return CleanupItem(kind: kind, isEnabled: CleanPreset.safe.includes(kind) && available, isAvailable: available)
        }
    }

    func sizeState(for item: CleanupItem) -> SizeState {
        guard item.kind.isMeasurable else { return .none }
        guard hasFolderAccess else { return .none }
        if let b = sizes[item.id] { return .known(b) }
        return .computing
    }

    func setFolderAccess(_ allowed: Bool) {
        guard hasFolderAccess != allowed else { return }
        hasFolderAccess = allowed
        if allowed {
            refreshAvailability()
            estimateSizes()
        } else {
            sizes.removeAll()
        }
    }

    func rescan() {
        freeSpace = FileCleaner.freeBytes()
        totalSpace = FileCleaner.totalBytes()
        guard hasFolderAccess else { return }
        refreshAvailability()
        estimateSizes()
    }

    // 后台并发估算各目录体积
    func estimateSizes() {
        guard hasFolderAccess else { return }
        estimateGeneration += 1
        let generation = estimateGeneration
        let measurable = items.filter { $0.kind.isMeasurable }
        guard !measurable.isEmpty else {
            isEstimating = false
            return
        }
        isEstimating = true
        for item in measurable {
            sizes.removeValue(forKey: item.id)
        }
        Task.detached(priority: .utility) {
            await withTaskGroup(of: (String, Int64).self) { group in
                for item in measurable {
                    let kind = item.kind
                    group.addTask {
                        (kind.id, FileCleaner.size(of: kind.measurablePaths))
                    }
                }
                for await (id, bytes) in group {
                    await MainActor.run {
                        guard self.estimateGeneration == generation else { return }
                        self.sizes[id] = bytes
                    }
                }
            }
            await MainActor.run {
                guard self.estimateGeneration == generation else { return }
                self.isEstimating = false
            }
        }
    }

    var selectedCount: Int { selectedKinds.count }

    // The same plan drives confirmation and execution; Trash always runs first.
    var selectedKinds: [CleanupKind] {
        items.filter { $0.isEnabled && $0.isAvailable }
            .map(\.kind)
            .sorted { cleanupOrder($0) < cleanupOrder($1) }
    }

    var activePreset: CleanPreset? {
        CleanPreset.allCases.first { preset in
            items.allSatisfy { $0.isEnabled == ($0.isAvailable && preset.includes($0.kind)) }
        }
    }

    var selectedMeasurableBytes: Int64 {
        items.reduce(0) { sum, item in
            guard item.isEnabled, item.isAvailable, let bytes = sizes[item.id] else { return sum }
            return sum + bytes
        }
    }

    var selectedRecoverableBytes: Int64 {
        items.reduce(0) { sum, item in
            guard item.isEnabled, item.isAvailable,
                  item.kind.safety == .trashRecoverable,
                  let bytes = sizes[item.id] else { return sum }
            return sum + bytes
        }
    }

    func size(for item: CleanupItem) -> Int64 {
        sizes[item.id] ?? 0
    }

    func applyPreset(_ preset: CleanPreset) {
        for idx in items.indices {
            items[idx].isEnabled = items[idx].isAvailable && preset.includes(items[idx].kind)
        }
    }

    func items(in category: CleanupCategory) -> [CleanupItem] {
        items.filter { $0.kind.category == category }
    }

    func binding(for item: CleanupItem) -> Binding<Bool> {
        Binding(
            get: { self.items.first { $0.id == item.id }?.isEnabled ?? false },
            set: { newValue in
                if let idx = self.items.firstIndex(where: { $0.id == item.id }) {
                    self.items[idx].isEnabled = newValue
                }
            }
        )
    }

    func matchesSelection(_ confirmedKinds: [CleanupKind]) -> Bool {
        !confirmedKinds.isEmpty && confirmedKinds == selectedKinds
    }

    func run(confirmedKinds: [CleanupKind]) async {
        // Do not execute a task added or changed after the confirmation was shown.
        guard hasFolderAccess, !isRunning, matchesSelection(confirmedKinds) else { return }
        isRunning = true
        finished = false
        freedBytes = 0
        movedToTrashBytes = 0
        progress = 0
        log = ""

        let before = FileCleaner.freeBytes()
        let selected = confirmedKinds
        var trashedItems: [TrashedItem] = []

        for (i, item) in selected.enumerated() {
            currentTask = item.title
            appendLog("\n==> \(item.title)\n")
            let kind = item
            // 后台执行阻塞命令，输出回主线程
            let result = await Task.detached(priority: .userInitiated) {
                CleanerEngine.execute(kind) { line in
                    Task { @MainActor in self.appendLog(line) }
                }
            }.value
            trashedItems.append(contentsOf: result.trashedItems)
            progress = Double(i + 1) / Double(max(selected.count, 1))
        }

        let after = FileCleaner.freeBytes()
        freedBytes = max(0, after - before)
        movedToTrashBytes = trashedItems.reduce(0) { $0 + $1.size }
        freeSpace = after
        totalSpace = FileCleaner.totalBytes()
        currentTask = ""
        isRunning = false
        finished = true
        DeletionHistoryStore.shared.record(
            title: String(localized: "history.batch.routine", defaultValue: "Routine cleanup"),
            tasks: selected.map(\.title),
            titleKey: DeletionBatch.routineKey,
            // 存 rawValue 而不是已翻译的标题：标题会进 JSON，换语言后老记录就成了
            // 另一种语言的残留。rawValue 稳定，显示时再换成当前语言的 title。
            taskKeys: selected.map(\.rawValue),
            items: trashedItems
        )
        writeHistory(
            tasks: selected.map(\.title),
            freed: freedBytes,
            movedToTrash: movedToTrashBytes
        )
        estimateSizes() // 清理后重新估算，体积应下降
    }

    // 将本次操作追加到 ~/Library/Logs/Cruft/operations.log
    private func writeHistory(tasks: [String], freed: Int64, movedToTrash: Int64) {
        let freedStr = ByteCountFormatter.string(fromByteCount: freed, countStyle: .file)
        let trashedStr = ByteCountFormatter.string(fromByteCount: movedToTrash, countStyle: .file)
        let stamp = ISO8601DateFormatter().string(from: Date())
        // 诊断日志，不面向用户，格式保持固定不随界面语言变。
        let line = "[\(stamp)] freed \(freedStr) | trashed \(trashedStr) | \(tasks.joined(separator: ", "))\n"
        Task.detached(priority: .utility) {
            let fm = FileManager.default
            let dir = ("~/Library/Logs/Cruft" as NSString).expandingTildeInPath
            try? fm.createDirectory(atPath: dir, withIntermediateDirectories: true)
            let file = (dir as NSString).appendingPathComponent("operations.log")
            guard let data = line.data(using: .utf8) else { return }
            if let handle = FileHandle(forWritingAtPath: file) {
                handle.seekToEndOfFile()
                handle.write(data)
                try? handle.close()
            } else {
                try? data.write(to: URL(fileURLWithPath: file))
            }
        }
    }

    private func appendLog(_ s: String) {
        log += s
        // 限制日志长度，避免超长文本拖慢 UI
        if log.count > 60_000 {
            log = String(log.suffix(50_000))
        }
    }

    private func refreshAvailability() {
        let fm = FileManager.default
        for index in items.indices {
            let kind = items[index].kind
            let available: Bool
            if let tool = kind.requiredTool {
                available = Shell.toolExists(tool)
            } else if kind.detectionPaths.isEmpty {
                available = true
            } else {
                available = kind.detectionPaths.contains {
                    fm.fileExists(atPath: ($0 as NSString).expandingTildeInPath)
                }
            }
            items[index].isAvailable = available
            if !available { items[index].isEnabled = false }
        }
    }

    private func cleanupOrder(_ kind: CleanupKind) -> Int {
        if kind == .trash { return 0 }
        if kind == .caches { return 1 }
        return (CleanupKind.allCases.firstIndex(of: kind) ?? 0) + 2
    }
}
