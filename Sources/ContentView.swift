import AppKit
import SwiftUI

enum Pane: String, CaseIterable, Identifiable {
    case tasks
    case projects
    case installers
    case applications
    case background
    case history

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tasks:
            return String(localized: "clean.title", defaultValue: "Clean")
        case .projects:
            return String(localized: "projects.title", defaultValue: "Build products")
        case .installers:
            return String(localized: "installers.title", defaultValue: "Installers")
        case .applications:
            return String(localized: "apps.title", defaultValue: "App cleanup")
        case .background:
            return String(localized: "btm.title", defaultValue: "Background apps")
        case .history:
            return String(localized: "history.title", defaultValue: "Restore history")
        }
    }

    var icon: String {
        switch self {
        case .tasks: return "square.grid.2x2"
        case .projects: return "shippingbox"
        case .installers: return "opticaldiscdrive"
        case .applications: return "app.badge.checkmark"
        case .background: return "waveform.path.ecg"
        case .history: return "clock.arrow.circlepath"
        }
    }
}

struct ContentView: View {
    @ObservedObject var router: CruftRouter
    @StateObject private var folderAccess = FolderAccessManager.shared
    @StateObject private var cleanerVM = CleanerViewModel()
    @StateObject private var projectsVM = ScanViewModel(mode: .projects)
    @StateObject private var installersVM = ScanViewModel(mode: .installers)
    @StateObject private var appsVM = AppCleanerViewModel()
    @StateObject private var btmVM = BTMViewModel()
    @StateObject private var history = DeletionHistoryStore.shared

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var confirmedCleanupKinds: [CleanupKind] = []
    @State private var showFolderAccess = false
    @State private var showCleanConfirm = false
    @State private var showProjectsConfirm = false
    @State private var showInstallersConfirm = false
    @State private var showAppUninstallConfirm = false

    private var pane: Pane { router.pane }

    private let projectRoots = ["~/Works", "~/Projects", "~/Developer"]

    private var drawerAnimation: Animation {
        reduceMotion ? .easeOut(duration: 0.12) : .snappy(duration: 0.25, extraBounce: 0)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            CruftTheme.canvas
                .ignoresSafeArea()

            TitlebarAppearanceBridge()
                .frame(width: 0, height: 0)

            VStack(spacing: 0) {
                if !folderAccess.hasFullDiskAccess {
                    FolderAccessBanner(
                        isChecking: folderAccess.isChecking,
                        showDetails: { showFolderAccess = true }
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 4)
                    .padding(.bottom, 8)
                }

                detailPane
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, folderAccess.hasFullDiskAccess ? 4 : 0)
            }

            VStack(spacing: 10) {
                if pane == .tasks && router.showRunLog {
                    RunLogDrawer(log: cleanerVM.log) {
                        withAnimation(drawerAnimation) { router.showRunLog = false }
                    }
                    .padding(.horizontal, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                floatingBottomBar
                    .padding(.horizontal, 18)
                    .padding(.bottom, 14)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .tint(CruftTheme.coral)
        .toolbar {
            horizonToolbarContent
        }
        .toolbarBackground(.hidden, for: .windowToolbar)
        .sheet(isPresented: $showFolderAccess) {
            FolderAccessSheet(manager: folderAccess)
        }
        .onAppear {
            folderAccess.check()
            syncFolderAccess(folderAccess.hasFullDiskAccess)
        }
        .onChange(of: folderAccess.hasFullDiskAccess) { _, allowed in
            syncFolderAccess(allowed)
        }
        .onChange(of: cleanerVM.isRunning) { _, running in
            if running {
                withAnimation(drawerAnimation) { router.showRunLog = true }
            }
        }
        .onChange(of: router.refreshTick) { _, _ in
            refreshCurrentPane()
        }
        .onChange(of: router.primaryActionTick) { _, _ in
            triggerCurrentPrimaryAction()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            folderAccess.check()
        }
        .confirmationDialog(
            String(localized: "clean.confirm.title", defaultValue: "Start this maintenance run?"),
            isPresented: $showCleanConfirm,
            titleVisibility: .visible
        ) {
            Button(
                String(localized: "clean.confirm.start",
                       defaultValue: "Start cleaning (\(confirmedCleanupKinds.count) tasks)"),
                role: .destructive
            ) {
                let confirmed = confirmedCleanupKinds
                Task { await cleanerVM.run(confirmedKinds: confirmed) }
            }
            Button(String(localized: "common.cancel", defaultValue: "Cancel"), role: .cancel) {}
        } message: {
            Text(cleanupConfirmationMessage)
        }
        .confirmationDialog(
            String(localized: "scan.confirm.title", defaultValue: "Move to the Trash?"),
            isPresented: $showProjectsConfirm,
            titleVisibility: .visible
        ) {
            Button(
                String(localized: "scan.confirm.move", defaultValue: "Move \(projectsVM.selectedCount) items"),
                role: .destructive
            ) {
                Task { _ = await projectsVM.deleteSelected() }
            }
            Button(String(localized: "common.cancel", defaultValue: "Cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "scan.confirm.message",
                        defaultValue: "The path mapping is saved, so Restore History can move these back. Once the Trash is emptied they’re gone."))
        }
        .confirmationDialog(
            String(localized: "scan.confirm.title", defaultValue: "Move to the Trash?"),
            isPresented: $showInstallersConfirm,
            titleVisibility: .visible
        ) {
            Button(
                String(localized: "scan.confirm.move", defaultValue: "Move \(installersVM.selectedCount) items"),
                role: .destructive
            ) {
                Task { _ = await installersVM.deleteSelected() }
            }
            Button(String(localized: "common.cancel", defaultValue: "Cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "scan.confirm.message",
                        defaultValue: "The path mapping is saved, so Restore History can move these back. Once the Trash is emptied they’re gone."))
        }
        .confirmationDialog(
            String(localized: "appsheet.confirm.title", defaultValue: "Uninstall and clean up?"),
            isPresented: $showAppUninstallConfirm,
            titleVisibility: .visible
        ) {
            Button(
                String(localized: "scan.confirm.move", defaultValue: "Move \(appsVM.selectedCount) items"),
                role: .destructive
            ) {
                Task { await appsVM.moveSelectedToTrash() }
            }
            Button(String(localized: "common.cancel", defaultValue: "Cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "appsheet.confirm.message",
                        defaultValue: "The selected items go to the Trash and a restore point is recorded. Cruft won’t force its way to admin rights, so a protected app may fail to move."))
        }
    }

    // MARK: - Native Unified Toolbar (Traffic Lights + Logo + Disk Strip + Presets)

    @ToolbarContentBuilder
    private var horizonToolbarContent: some ToolbarContent {
        if #available(macOS 26.0, *) {
            ToolbarItem(placement: .navigation) {
                brandLockup
            }
            .sharedBackgroundVisibility(.hidden)

            ToolbarItem(placement: .principal) {
                HorizonDiskStripView(
                    totalSpace: cleanerVM.totalSpace,
                    freeSpace: cleanerVM.freeSpace,
                    reclaimableBytes: activeReclaimableBytes
                )
                .frame(minWidth: 300, idealWidth: 520, maxWidth: 660)
            }
            .sharedBackgroundVisibility(.hidden)

            ToolbarItem(placement: .primaryAction) {
                toolbarTrailingControl
            }
            .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .navigation) {
                brandLockup
            }

            ToolbarItem(placement: .principal) {
                HorizonDiskStripView(
                    totalSpace: cleanerVM.totalSpace,
                    freeSpace: cleanerVM.freeSpace,
                    reclaimableBytes: activeReclaimableBytes
                )
                .frame(minWidth: 300, idealWidth: 520, maxWidth: 660)
            }

            ToolbarItem(placement: .primaryAction) {
                toolbarTrailingControl
            }
        }
    }

    private var appVersion: String? {
        guard let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
              !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return v
    }

    private var brandLockup: some View {
        HStack(spacing: 8) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 24, height: 24)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(verbatim: "Cruft")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(CruftTheme.ink)
                    .fixedSize()
                if let version = appVersion {
                    Text(verbatim: "v\(version)")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(CruftTheme.ink3)
                        .fixedSize()
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(CruftTheme.surface2, in: Capsule())
                }
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .padding(.leading, 4)
    }

    @ViewBuilder
    private var toolbarTrailingControl: some View {
        if pane == .tasks {
            HStack(spacing: 3) {
                ForEach(CleanPreset.allCases) { preset in
                    let isActive = cleanerVM.activePreset == preset
                    Button {
                        cleanerVM.applyPreset(preset)
                    } label: {
                        Text(preset.title)
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(isActive ? CruftTheme.accentText : CruftTheme.ink2)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5.5)
                            .background(
                                isActive ? CruftTheme.accentSoft : .clear,
                                in: RoundedRectangle(cornerRadius: 7.5, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(cleanerVM.isRunning)
                }
            }
            .padding(3)
            .background(CruftTheme.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(CruftTheme.border, lineWidth: 1)
            }
            .fixedSize(horizontal: true, vertical: false)
        } else {
            Button {
                if !folderAccess.hasFullDiskAccess {
                    showFolderAccess = true
                }
            } label: {
                SemanticPill(
                    text: folderAccess.hasFullDiskAccess
                        ? String(localized: "access.pill.on", defaultValue: "Full Disk Access On")
                        : String(localized: "access.pill.off", defaultValue: "Disk Access Needed"),
                    icon: folderAccess.hasFullDiskAccess ? "checkmark.shield" : "lock.shield",
                    style: folderAccess.hasFullDiskAccess ? .safe : .warn
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var activeReclaimableBytes: Int64 {
        switch pane {
        case .tasks: return cleanerVM.selectedMeasurableBytes
        case .projects: return projectsVM.selectedBytes
        case .installers: return installersVM.selectedBytes
        case .applications: return appsVM.selectedBytes
        case .background, .history: return cleanerVM.selectedMeasurableBytes
        }
    }

    // MARK: - Detail Panes

    @ViewBuilder
    private var detailPane: some View {
        switch pane {
        case .tasks:
            CleanPane(
                vm: cleanerVM,
                hasFolderAccess: folderAccess.hasFullDiskAccess
            )
        case .projects:
            ProjectsPane(
                vm: projectsVM,
                roots: projectRoots,
                hasFolderAccess: folderAccess.hasFullDiskAccess,
                requestFolderAccess: { showFolderAccess = true }
            )
        case .installers:
            InstallersPane(
                vm: installersVM,
                roots: projectRoots,
                hasFolderAccess: folderAccess.hasFullDiskAccess,
                requestFolderAccess: { showFolderAccess = true }
            )
        case .applications:
            ApplicationsPane(
                vm: appsVM,
                hasFolderAccess: folderAccess.hasFullDiskAccess,
                focusSearchTick: router.focusSearchTick,
                requestFolderAccess: { showFolderAccess = true }
            )
        case .background:
            BackgroundPane(
                vm: btmVM,
                hasFolderAccess: folderAccess.hasFullDiskAccess,
                focusSearchTick: router.focusSearchTick,
                requestFolderAccess: { showFolderAccess = true }
            )
        case .history:
            HistoryPane(
                store: history,
                hasFolderAccess: folderAccess.hasFullDiskAccess,
                requestFolderAccess: { showFolderAccess = true }
            )
        }
    }

    // MARK: - Floating Bottom Dock + Context-Aware Action Capsule

    private var floatingBottomBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(Pane.allCases) { item in
                    dockButton(for: item)
                }
            }
            .padding(4)
            .background(CruftTheme.dockBackground, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(CruftTheme.borderStrong, lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)

            Spacer(minLength: 6)

            contextActionCapsule
                .padding(.leading, 12)
                .padding(.trailing, 4)
                .padding(.vertical, 4)
                .background(CruftTheme.dockBackground, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .stroke(CruftTheme.borderStrong, lineWidth: 1)
                }
                .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)
        }
    }

    private func dockButton(for item: Pane) -> some View {
        let isSelected = pane == item
        let badge = dockBadge(for: item)

        return Button {
            router.pane = item
        } label: {
            HStack(spacing: 4) {
                Image(systemName: item.icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(item.title)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                    .fixedSize()
                if let badge {
                    Text(verbatim: badge)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(
                            isSelected ? CruftTheme.surface : CruftTheme.surface2,
                            in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                        )
                }
            }
            .foregroundStyle(isSelected ? CruftTheme.accentText : CruftTheme.ink2)
            .padding(.horizontal, 7)
            .padding(.vertical, 6.5)
            .background(
                isSelected ? CruftTheme.accentSoft : .clear,
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(CruftTheme.accentBorder, lineWidth: 1)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func dockBadge(for item: Pane) -> String? {
        switch item {
        case .tasks:
            let bytes = cleanerVM.selectedMeasurableBytes
            return bytes > 0 ? byteString(bytes) : nil
        case .projects:
            return projectsVM.hasScanned && projectsVM.selectedBytes > 0 ? byteString(projectsVM.selectedBytes) : nil
        case .installers:
            return installersVM.hasScanned && installersVM.totalBytes > 0 ? byteString(installersVM.totalBytes) : nil
        case .applications:
            return appsVM.hasScannedApps ? "\(appsVM.apps.count)" : nil
        case .background:
            return btmVM.hasLoaded && btmVM.orphanCount > 0 ? "\(btmVM.orphanCount)" : nil
        case .history:
            return history.batches.isEmpty ? nil : "\(history.batches.count)"
        }
    }

    @ViewBuilder
    private var contextActionCapsule: some View {
        switch pane {
        case .tasks:
            cleanActionCapsule
        case .projects:
            scanActionCapsule(vm: projectsVM, showConfirm: $showProjectsConfirm)
        case .installers:
            scanActionCapsule(vm: installersVM, showConfirm: $showInstallersConfirm)
        case .applications:
            appsActionCapsule
        case .background:
            backgroundActionCapsule
        case .history:
            historyActionCapsule
        }
    }

    private var cleanActionCapsule: some View {
        HStack(spacing: 10) {
            if cleanerVM.isRunning {
                ProgressView(value: cleanerVM.progress)
                    .frame(width: 90)
                Text(cleanerVM.currentTask)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CruftTheme.ink2)
                    .lineLimit(1)
                    .frame(maxWidth: 150, alignment: .leading)
            } else if cleanerVM.finished {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(MosaicTone.sage.bar)
                Text(String(localized: "clean.footer.result",
                            defaultValue: "\(byteString(cleanerVM.movedToTrashBytes)) moved to the Trash · \(byteString(cleanerVM.freedBytes)) actually freed"))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(CruftTheme.ink)
                    .lineLimit(1)
            } else {
                Text(String(localized: "clean.footer.selected",
                            defaultValue: "\(cleanerVM.selectedCount) tasks selected"))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CruftTheme.ink2)
                    .lineLimit(1)
                    .fixedSize()
            }

            Button {
                if folderAccess.hasFullDiskAccess {
                    cleanerVM.rescan()
                } else {
                    showFolderAccess = true
                }
            } label: {
                if cleanerVM.isEstimating {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 12, height: 12)
                } else {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(CeramicButtonStyle(horizontalPadding: 9))
            .disabled(cleanerVM.isRunning || cleanerVM.isEstimating)
            .help(String(localized: "scan.rescan", defaultValue: "Scan again"))

            Button {
                withAnimation(drawerAnimation) { router.showRunLog.toggle() }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "terminal")
                        .font(.system(size: 11, weight: .semibold))
                    if !router.showRunLog && !cleanerVM.log.isEmpty {
                        Circle()
                            .fill(CruftTheme.accentSolid)
                            .frame(width: 5, height: 5)
                    }
                }
            }
            .buttonStyle(CeramicButtonStyle(horizontalPadding: 9))
            .help(String(localized: "log.title", defaultValue: "Run log"))

            Button {
                guard folderAccess.hasFullDiskAccess else {
                    showFolderAccess = true
                    return
                }
                prepareCleanupConfirmation()
            } label: {
                Label(
                    cleanerVM.selectedMeasurableBytes > 0
                        ? String(localized: "clean.start.bytes",
                                 defaultValue: "Sweep \(byteString(cleanerVM.selectedMeasurableBytes))")
                        : String(localized: "clean.start", defaultValue: "Start maintenance"),
                    systemImage: "wind"
                )
            }
            .buttonStyle(AccentButtonStyle())
            .keyboardShortcut(.defaultAction)
            .disabled(cleanerVM.isRunning || cleanerVM.selectedCount == 0)
        }
    }

    private func scanActionCapsule(vm: ScanViewModel, showConfirm: Binding<Bool>) -> some View {
        HStack(spacing: 10) {
            if vm.hasScanned {
                Text(String(localized: "scan.footer.selected",
                            defaultValue: "\(vm.selectedCount) selected · \(byteString(vm.selectedBytes))"))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CruftTheme.ink2)
                    .lineLimit(1)
            } else {
                Text(String(localized: "scan.footer.notscanned", defaultValue: "Not scanned yet"))
                    .font(.system(size: 11.5))
                    .foregroundStyle(CruftTheme.ink2)
            }

            if vm.lastFailedCount > 0 {
                Text(String(localized: "scan.footer.failed",
                            defaultValue: "· \(vm.lastFailedCount) failed to move"))
                    .font(.system(size: 11.5))
                    .foregroundStyle(CruftTheme.pillWarnInk)
            }

            Button {
                if folderAccess.hasFullDiskAccess {
                    vm.scan(roots: projectRoots)
                } else {
                    showFolderAccess = true
                }
            } label: {
                Label(
                    vm.hasScanned
                        ? String(localized: "scan.rescan", defaultValue: "Scan again")
                        : String(localized: "scan.scan", defaultValue: "Scan"),
                    systemImage: "arrow.clockwise"
                )
            }
            .buttonStyle(CeramicButtonStyle())
            .disabled(vm.isScanning || vm.isDeleting)

            Button {
                showConfirm.wrappedValue = true
            } label: {
                Label(String(localized: "common.movetotrash", defaultValue: "Move to Trash"),
                      systemImage: "trash")
            }
            .buttonStyle(AccentButtonStyle())
            .disabled(vm.selectedCount == 0 || vm.isScanning || vm.isDeleting)
        }
    }

    private var appsActionCapsule: some View {
        HStack(spacing: 10) {
            if let app = appsVM.selectedApp {
                Text(String(localized: "appsheet.selected",
                            defaultValue: "\(appsVM.selectedCount) selected · \(byteString(appsVM.selectedBytes))"))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CruftTheme.ink2)
                    .lineLimit(1)
                    .id(app.id)
            } else if !appsVM.statusMessage.isEmpty {
                Text(appsVM.statusMessage)
                    .font(.system(size: 11.5))
                    .foregroundStyle(CruftTheme.ink2)
                    .lineLimit(1)
            }

            Button {
                if folderAccess.hasFullDiskAccess {
                    appsVM.scanApps()
                } else {
                    showFolderAccess = true
                }
            } label: {
                Label(
                    appsVM.hasScannedApps
                        ? String(localized: "scan.rescan", defaultValue: "Scan again")
                        : String(localized: "apps.scan", defaultValue: "Scan apps"),
                    systemImage: "arrow.clockwise"
                )
            }
            .buttonStyle(CeramicButtonStyle())
            .disabled(appsVM.isScanningApps)

            Button {
                showAppUninstallConfirm = true
            } label: {
                Label(
                    appsVM.isDeleting
                        ? String(localized: "appsheet.moving", defaultValue: "Moving…")
                        : String(localized: "common.movetotrash", defaultValue: "Move to Trash"),
                    systemImage: "trash"
                )
            }
            .buttonStyle(AccentButtonStyle())
            .disabled(appsVM.selectedApp == nil || appsVM.selectedCount == 0 || appsVM.isScanningRelated || appsVM.isDeleting)
        }
    }

    private var backgroundActionCapsule: some View {
        HStack(spacing: 10) {
            if btmVM.hasLoaded {
                Text(String(localized: "btm.footer",
                            defaultValue: "\(btmVM.enabledCount) enabled · \(btmVM.orphanCount) stale"))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(CruftTheme.ink2)
            }

            Button {
                if folderAccess.hasFullDiskAccess {
                    btmVM.load()
                } else {
                    showFolderAccess = true
                }
            } label: {
                Label(
                    btmVM.hasLoaded
                        ? String(localized: "btm.refresh", defaultValue: "Refresh")
                        : String(localized: "btm.load", defaultValue: "Read"),
                    systemImage: "arrow.clockwise"
                )
            }
            .buttonStyle(CeramicButtonStyle())
            .disabled(btmVM.isLoading)

            Button {
                if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
                    NSWorkspace.shared.open(url)
                }
            } label: {
                Label(String(localized: "btm.systemsettings", defaultValue: "System Settings"),
                      systemImage: "gear")
            }
            .buttonStyle(CeramicButtonStyle())
        }
    }

    private var historyActionCapsule: some View {
        HStack(spacing: 10) {
            Text(folderAccess.hasFullDiskAccess
                 ? String(localized: "history.footer.recoverable",
                          defaultValue: "Restorable: \(byteString(history.recoverableBytes))")
                 : String(localized: "history.metric.needauth", defaultValue: "Needs access"))
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(folderAccess.hasFullDiskAccess ? CruftTheme.pillSafeInk : CruftTheme.ink2)

            Button {
                if folderAccess.hasFullDiskAccess {
                    history.refreshAvailability()
                } else {
                    showFolderAccess = true
                }
            } label: {
                Label(String(localized: "btm.refresh", defaultValue: "Refresh"),
                      systemImage: "arrow.clockwise")
            }
            .buttonStyle(CeramicButtonStyle())
        }
    }

    private func refreshCurrentPane() {
        guard folderAccess.hasFullDiskAccess else {
            showFolderAccess = true
            return
        }
        switch pane {
        case .tasks:
            cleanerVM.rescan()
        case .projects:
            projectsVM.scan(roots: projectRoots)
        case .installers:
            installersVM.scan(roots: projectRoots)
        case .applications:
            appsVM.scanApps()
        case .background:
            btmVM.load()
        case .history:
            history.refreshAvailability()
        }
    }

    private func triggerCurrentPrimaryAction() {
        guard folderAccess.hasFullDiskAccess else {
            showFolderAccess = true
            return
        }
        switch pane {
        case .tasks:
            if !cleanerVM.isRunning && cleanerVM.selectedCount > 0 {
                prepareCleanupConfirmation()
            }
        case .projects:
            if !projectsVM.isScanning && !projectsVM.isDeleting && projectsVM.selectedCount > 0 {
                showProjectsConfirm = true
            }
        case .installers:
            if !installersVM.isScanning && !installersVM.isDeleting && installersVM.selectedCount > 0 {
                showInstallersConfirm = true
            }
        case .applications:
            if appsVM.selectedApp != nil && appsVM.selectedCount > 0 && !appsVM.isScanningRelated && !appsVM.isDeleting {
                showAppUninstallConfirm = true
            }
        case .background:
            if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
                NSWorkspace.shared.open(url)
            }
        case .history:
            history.refreshAvailability()
        }
    }

    private func prepareCleanupConfirmation() {
        confirmedCleanupKinds = cleanerVM.selectedKinds
        showCleanConfirm = !confirmedCleanupKinds.isEmpty
    }

    private var cleanupConfirmationMessage: String {
        let base = String(localized: "clean.confirm.message",
                          defaultValue: "File tasks move things to the Trash and record a restore point. Command tasks, emptying the Trash and Docker prune can’t be undone.")
        let risks = confirmedCleanupKinds.filter { $0.safety == .irreversible || $0.safety == .mixedRisk }
        guard !risks.isEmpty else { return base }
        let taskNames = risks.map(\.title).joined(separator: " · ")
        let warning = String(localized: "clean.confirm.riskyTasks",
                             defaultValue: "Selected high-risk tasks: \(taskNames)")
        let xcodeWarning = confirmedCleanupKinds.contains(.xcode)
            ? "\n" + String(localized: "clean.confirm.xcode", defaultValue: "Xcode cleanup moves release archives and debug symbols to Trash and permanently deletes unavailable simulators.")
            : ""
        return base + "\n\n" + warning + xcodeWarning
    }

    private func syncFolderAccess(_ allowed: Bool) {
        cleanerVM.setFolderAccess(allowed)
        history.setFolderAccess(allowed)
    }
}

private struct HorizonDiskStripView: View {
    let totalSpace: Int64
    let freeSpace: Int64
    let reclaimableBytes: Int64

    var body: some View {
        let total = max(1, totalSpace)
        let free = max(0, freeSpace)
        let reclaimable = max(0, reclaimableBytes)
        let used = max(0, total - free)
        let remainingUsed = max(0, used - reclaimable)
        let usedFraction = min(1, Double(remainingUsed) / Double(total))
        let reclaimFraction = min(1 - usedFraction, Double(reclaimable) / Double(total))
        let projectedFree = min(total, free + reclaimable)

        HStack(spacing: 10) {
            HStack(spacing: 5) {
                Image(systemName: "internaldrive")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(CruftTheme.ink2)
                Text(byteString(totalSpace))
                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(CruftTheme.ink)
            }
            .fixedSize()

            GeometryReader { geo in
                let innerWidth = max(0, geo.size.width - 3)
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                        .fill(CruftTheme.surface2)
                    HStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(CruftTheme.borderStrong)
                            .frame(width: innerWidth * usedFraction)
                        if reclaimable > 0 {
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(CruftTheme.accentSolid)
                                .frame(width: max(8, innerWidth * reclaimFraction))
                        }
                    }
                    .padding(1.5)
                }
            }
            .frame(minWidth: 64)
            .frame(height: 9)

            HStack(spacing: 4) {
                Text(String(localized: "storage.free", defaultValue: "Free space"))
                    .font(.system(size: 11))
                    .foregroundStyle(CruftTheme.ink2)
                Text(byteString(free))
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(CruftTheme.ink2)
                if reclaimable > 0 {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(CruftTheme.ink3)
                    Text(byteString(projectedFree))
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(CruftTheme.pillSafeInk)
                }
            }
            .fixedSize()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6.5)
        .background(CruftTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(CruftTheme.border, lineWidth: 1)
        }
    }
}

/// Ensures the native unified toolbar draws flush on the warm canvas without a hairline divider.
private struct TitlebarAppearanceBridge: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            configure(window)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            guard let window = nsView.window else { return }
            configure(window)
        }
    }

    private func configure(_ window: NSWindow) {
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.toolbar?.showsBaselineSeparator = false
        window.backgroundColor = NSColor(CruftTheme.canvas)
    }
}

#Preview {
    ContentView(router: CruftRouter())
        .frame(width: 1120, height: 760)
}
