import SwiftUI

// MARK: - Clean Mosaic Tiles

struct CleanMosaicTile: View {
    let item: CleanupItem
    let isEnabled: Bool
    let locked: Bool
    let sizeState: CleanerViewModel.SizeState
    var isHero: Bool = false
    var isCompact: Bool = false
    let onToggle: () -> Void

    @State private var showInfo = false

    private var active: Bool { item.isAvailable && isEnabled }
    private var tone: MosaicTone { item.kind.tone }

    var body: some View {
        AcrylicTileContainer(tone: tone, isSelected: active, padding: isCompact ? 12 : 14) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: isHero ? 10 : 7.5, style: .continuous)
                            .fill(active ? CruftTheme.pillOnTileBg : CruftTheme.surface2)
                        Image(systemName: item.kind.icon)
                            .font(.system(size: isHero ? 16 : 12.5, weight: .semibold))
                            .foregroundStyle(active ? tone.ink : CruftTheme.ink2)
                    }
                    .frame(width: isHero ? 34 : 26, height: isHero ? 34 : 26)

                    Spacer(minLength: 4)

                    SemanticPill(
                        text: item.kind.safety.label,
                        icon: item.kind.safety.icon,
                        style: active ? .onTile(tone) : item.kind.safety.pillStyle
                    )
                    .fixedSize()

                    Button {
                        showInfo.toggle()
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 12.5))
                            .foregroundStyle(active ? tone.sub : CruftTheme.ink3)
                    }
                    .buttonStyle(.plain)
                    .help(String(localized: "task.details.help", defaultValue: "See what gets cleaned"))
                    .popover(isPresented: $showInfo, arrowEdge: .bottom) {
                        DetailPopover(kind: item.kind)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.kind.title)
                        .font(.system(size: isHero ? 16 : (isCompact ? 12.5 : 13.5), weight: .bold))
                        .foregroundStyle(active ? tone.ink : CruftTheme.ink)
                        .lineLimit(1)
                    if !item.isAvailable || (isHero && hasMeasuredSize) {
                        Text(subtitleText)
                            .font(.system(size: isHero ? 11.5 : 10.5))
                            .foregroundStyle(active ? tone.sub : CruftTheme.ink2)
                            .lineLimit(isHero ? 2 : 1)
                    }
                }
                .padding(.top, isHero ? 14 : 9)

                Spacer(minLength: isCompact ? 6 : 10)

                HStack(alignment: .lastTextBaseline, spacing: 8) {
                    sizeValueView
                    Spacer(minLength: 4)
                    statusFootnote
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .opacity(item.isAvailable ? 1 : 0.55)
        .contentShape(Rectangle())
        .onTapGesture {
            guard item.isAvailable && !locked else { return }
            onToggle()
        }
        .accessibilityAddTraits(.isButton)
    }

    private var hasMeasuredSize: Bool {
        if case .known = sizeState { return true }
        return false
    }

    private var subtitleText: String {
        if item.isAvailable {
            return item.kind.subtitle
        }
        return item.kind.requiredTool.map {
            String(localized: "task.unavailable.tool",
                   defaultValue: "\($0) isn’t installed, so this is off")
        } ?? String(localized: "task.unavailable", defaultValue: "Not detected, so this is off")
    }

    @ViewBuilder
    private var sizeValueView: some View {
        switch sizeState {
        case .known(let bytes):
            Text(byteString(bytes))
                .font(.system(size: isHero ? 32 : (isCompact ? 16.5 : 21), weight: .heavy, design: .monospaced))
                .foregroundStyle(active ? tone.ink : CruftTheme.ink)
                .lineLimit(1)
        case .computing:
            Text(String(localized: "task.size.computing", defaultValue: "Measuring…"))
                .font(.system(size: isHero ? 18 : 13, weight: .semibold))
                .foregroundStyle(active ? tone.sub : CruftTheme.ink3)
        case .none:
            Text(item.kind.subtitle)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(active ? tone.sub : CruftTheme.ink2)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }

    private var statusFootnote: some View {
        HStack(spacing: 4) {
            if active {
                Image(systemName: "checkmark")
                    .font(.system(size: 9.5, weight: .heavy))
                Text(String(localized: "tile.selected", defaultValue: "Selected"))
            } else if item.isAvailable {
                Text(String(localized: "tile.tapToInclude", defaultValue: "Tap to include"))
            }
        }
        .font(.system(size: 10.5, weight: .semibold))
        .foregroundStyle(active ? tone.sub : CruftTheme.ink3)
    }
}

struct CleanCompactChip: View {
    let item: CleanupItem
    let isEnabled: Bool
    let locked: Bool
    let sizeState: CleanerViewModel.SizeState
    let onToggle: () -> Void

    @State private var showInfo = false

    private var active: Bool { item.isAvailable && isEnabled }
    private var tone: MosaicTone { item.kind.tone }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: item.kind.icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(active ? tone.ink : CruftTheme.ink2)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.kind.title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(active ? tone.ink : CruftTheme.ink)
                    .lineLimit(1)
                if case .known(let bytes) = sizeState {
                    Text(byteString(bytes))
                        .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                        .foregroundStyle(active ? tone.sub : CruftTheme.ink3)
                }
            }
            Spacer(minLength: 2)
            Button {
                showInfo.toggle()
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: 11))
                    .foregroundStyle(active ? tone.sub : CruftTheme.ink3)
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showInfo, arrowEdge: .bottom) {
                DetailPopover(kind: item.kind)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(
            active ? tone.bg : CruftTheme.surface2,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(active ? tone.border : .clear, lineWidth: 1)
        }
        .opacity(item.isAvailable ? 1 : 0.48)
        .contentShape(Rectangle())
        .onTapGesture {
            guard item.isAvailable && !locked else { return }
            onToggle()
        }
    }
}

// MARK: - Build Products & Installers Tiles

struct ProjectArtifactTile: View {
    let item: ScanItem
    let tone: MosaicTone
    let onToggle: () -> Void

    private var isFresh: Bool { item.daysAgo < 7 }

    var body: some View {
        AcrylicTileContainer(tone: tone, isSelected: item.isSelected, padding: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(item.projectName)
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    SemanticPill(
                        text: isFresh
                            ? String(localized: "projects.age.protected",
                                     defaultValue: "\(item.daysAgo)d · Safe")
                            : String(localized: "projects.age.idle",
                                     defaultValue: "\(item.daysAgo)d ago"),
                        style: item.isSelected ? .onTile(tone) : (isFresh ? .safe : .muted)
                    )
                }

                Spacer(minLength: 4)

                HStack(alignment: .lastTextBaseline) {
                    Text(item.artifactKind)
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(item.isSelected ? tone.sub : CruftTheme.ink3)
                        .lineLimit(1)
                    Spacer()
                    Text(byteString(item.size))
                        .font(.system(size: 16, weight: .heavy, design: .monospaced))
                        .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(item.isSelected
            ? String(localized: "scan.row.deselect", defaultValue: "Deselect \(item.title)")
            : String(localized: "scan.row.select", defaultValue: "Select \(item.title)"))
    }
}

struct InstallerMosaicTile: View {
    let item: ScanItem
    let tone: MosaicTone
    var isHero: Bool = false
    let onToggle: () -> Void

    var body: some View {
        AcrylicTileContainer(tone: tone, isSelected: item.isSelected, padding: isHero ? 16 : 13) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(item.isSelected ? CruftTheme.pillOnTileBg : CruftTheme.surface2)
                        Image(systemName: item.artifactKind == "PKG" ? "shippingbox" : "opticaldiscdrive")
                            .font(.system(size: isHero ? 18 : 14, weight: .semibold))
                            .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink2)
                    }
                    .frame(width: isHero ? 40 : 32, height: isHero ? 40 : 32)

                    Spacer()

                    SemanticPill(
                        text: String(localized: "projects.age.idle", defaultValue: "\(item.daysAgo)d ago"),
                        icon: "clock",
                        style: item.isSelected ? .onTile(tone) : (item.daysAgo >= 30 ? .warn : .muted)
                    )
                }

                Spacer(minLength: isHero ? 10 : 6)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: isHero ? 17 : 13, weight: .bold))
                        .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text(verbatim: "\(item.location) · \(item.artifactKind)")
                        .font(.system(size: 10.5, design: .monospaced))
                        .foregroundStyle(item.isSelected ? tone.sub : CruftTheme.ink2)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                HStack(alignment: .lastTextBaseline) {
                    Text(byteString(item.size))
                        .font(.system(size: isHero ? 34 : 21, weight: .heavy, design: .monospaced))
                        .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                    Spacer()
                    SemanticPill(
                        text: item.isSelected
                            ? String(localized: "tile.selected", defaultValue: "Selected")
                            : String(localized: "tile.tapToInclude", defaultValue: "Tap to include"),
                        icon: item.isSelected ? "checkmark" : nil,
                        style: item.isSelected ? .onTile(tone) : .muted
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - App Cleanup Rail & Related Footprint Tiles

struct AppRailCard: View {
    let app: InstalledApplication
    let isSelected: Bool
    let maxSize: Int64
    let tone: MosaicTone
    let onSelect: () -> Void

    private var ratio: Double {
        guard maxSize > 0, app.size > 0 else { return 0.08 }
        return max(0.08, min(1, Double(app.size) / Double(maxSize)))
    }

    var body: some View {
        HStack(spacing: 11) {
            AppIconView(path: app.path, size: 36)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(app.name)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(isSelected ? MosaicTone.coral.ink : CruftTheme.ink)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text(app.size > 0
                         ? byteString(app.size)
                         : String(localized: "app.size.pending", defaultValue: "Size not checked yet"))
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(isSelected ? MosaicTone.coral.ink : CruftTheme.ink2)
                }

                Text(app.bundleIdentifier.isEmpty ? app.path : app.bundleIdentifier)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(isSelected ? MosaicTone.coral.sub : CruftTheme.ink3)
                    .lineLimit(1)
                    .truncationMode(.middle)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(isSelected ? CruftTheme.pillOnTileBg : CruftTheme.surface2)
                        Capsule()
                            .fill(isSelected ? CruftTheme.accentSolid : tone.bar)
                            .frame(width: geo.size.width * ratio)
                    }
                }
                .frame(height: 4)
                .padding(.top, 2)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            isSelected ? MosaicTone.coral.bg : CruftTheme.surface,
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isSelected ? MosaicTone.coral.border : CruftTheme.border, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}

struct AppRelatedTile: View {
    let item: AppCleanupItem
    let onToggle: () -> Void

    private var tone: MosaicTone {
        if item.isApplication { return .coral }
        return item.confidence == .exact ? .sage : .honey
    }

    var body: some View {
        AcrylicTileContainer(tone: tone, isSelected: item.isSelected, padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    if item.isApplication {
                        AppIconView(path: item.path, size: 28)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(item.isSelected ? CruftTheme.pillOnTileBg : CruftTheme.surface2)
                            Image(systemName: "folder")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink2)
                        }
                        .frame(width: 28, height: 28)
                    }
                    Spacer()
                    SemanticPill(
                        text: item.isApplication
                            ? String(localized: "app.reason.itself", defaultValue: "The app itself")
                            : item.confidence.title,
                        icon: item.confidence == .exact ? "checkmark.shield" : "exclamationmark.triangle",
                        style: item.isSelected ? .onTile(tone) : (item.confidence == .exact ? .safe : .warn)
                    )
                }

                Spacer(minLength: 6)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text(item.location)
                        .font(.system(size: 10.5, design: .monospaced))
                        .foregroundStyle(item.isSelected ? tone.sub : CruftTheme.ink2)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 6)

                HStack(alignment: .lastTextBaseline) {
                    Text(byteString(item.size))
                        .font(.system(size: 20, weight: .heavy, design: .monospaced))
                        .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                    Spacer()
                    HStack(spacing: 4) {
                        if item.isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 9.5, weight: .heavy))
                            Text(String(localized: "tile.selected", defaultValue: "Selected"))
                        } else {
                            Text(String(localized: "tile.tapToInclude", defaultValue: "Tap to include"))
                        }
                    }
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(item.isSelected ? tone.sub : CruftTheme.ink3)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
    }
}

// MARK: - Background Signal Card

struct BTMSignalCard: View {
    let item: BTMItem
    @State private var showInfo = false

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Circle()
                    .fill(dotColor)
                    .frame(width: 7.5, height: 7.5)
                Text(item.name.isEmpty
                     ? String(localized: "btm.unnamed", defaultValue: "(unnamed)")
                     : item.name)
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(item.isOrphaned ? MosaicTone.honey.ink : CruftTheme.ink)
                    .lineLimit(1)
                Spacer(minLength: 4)
                if item.isOrphaned {
                    SemanticPill(
                        text: String(localized: "btm.stale", defaultValue: "Stale"),
                        icon: "link.badge.plus",
                        style: .warn
                    )
                } else {
                    SemanticPill(
                        text: item.isEnabled
                            ? String(localized: "btm.enabled", defaultValue: "Enabled")
                            : String(localized: "btm.disabled", defaultValue: "Disabled"),
                        style: item.isEnabled ? .safe : .muted
                    )
                }
                Button {
                    showInfo.toggle()
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 12))
                        .foregroundStyle(item.isOrphaned ? MosaicTone.honey.sub : CruftTheme.ink3)
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showInfo, arrowEdge: .bottom) {
                    BTMDetailPopover(item: item)
                }
            }

            if !item.developer.isEmpty {
                Text(item.developer)
                    .font(.system(size: 11))
                    .foregroundStyle(item.isOrphaned ? MosaicTone.honey.sub : CruftTheme.ink2)
                    .lineLimit(1)
            }

            Text(item.location)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(item.isOrphaned ? MosaicTone.honey.sub : CruftTheme.ink3)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            item.isOrphaned ? MosaicTone.honey.bg : CruftTheme.canvas,
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(item.isOrphaned ? MosaicTone.honey.border : CruftTheme.border, lineWidth: 1)
        }
        .opacity(item.isEnabled || item.isOrphaned ? 1 : 0.62)
    }

    private var dotColor: Color {
        if item.isOrphaned { return MosaicTone.honey.bar }
        return item.isEnabled ? MosaicTone.sage.bar : CruftTheme.ink3
    }
}

// MARK: - Popovers & Run Log Drawer

struct RunLogDrawer: View {
    let log: String
    let onClose: () -> Void

    var body: some View {
        SurfaceCard(padding: 0) {
            VStack(spacing: 0) {
                HStack {
                    Label(String(localized: "log.title", defaultValue: "Run log"), systemImage: "terminal")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundStyle(CruftTheme.ink2)
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(CruftTheme.ink3)
                            .padding(5)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(CruftTheme.surfaceWarm)

                Divider()

                ScrollViewReader { proxy in
                    ScrollView {
                        Text(log.isEmpty
                             ? String(localized: "log.empty", defaultValue: "Task output shows up here.")
                             : log)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(log.isEmpty ? CruftTheme.ink3 : CruftTheme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                            .padding(12)
                            .id("log-tail")
                    }
                    .frame(height: 150)
                    .onChange(of: log) { _, _ in
                        proxy.scrollTo("log-tail", anchor: .bottom)
                    }
                }
            }
        }
        .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 6)
    }
}

struct BTMDetailPopover: View {
    let item: BTMItem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(item.name.isEmpty
                  ? String(localized: "btm.unnamed", defaultValue: "(unnamed)")
                  : item.name,
                  systemImage: item.icon)
                .font(.headline)
            row(String(localized: "btm.field.type", defaultValue: "Type"), item.typeLabel)
            row(String(localized: "btm.field.status", defaultValue: "Status"), item.dispositionRaw)
            row(String(localized: "btm.field.developer", defaultValue: "Developer"), item.developer)
            row("Team ID", item.teamID)
            row("Bundle ID", item.bundleID)
            row(String(localized: "btm.field.location", defaultValue: "Location"),
                item.isOrphaned
                    ? String(localized: "btm.location.missing",
                             defaultValue: "\(item.location)  ⚠︎ file is missing")
                    : item.location)
            row(String(localized: "btm.field.lastuse", defaultValue: "Last used"), item.lastUse)
        }
        .padding(16)
        .frame(width: 400, alignment: .leading)
    }

    @ViewBuilder
    private func row(_ label: String, _ value: String) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.caption2).foregroundStyle(.secondary)
                Text(value)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct DetailPopover: View {
    let kind: CleanupKind

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(kind.title, systemImage: kind.icon).font(.headline)
            ForEach(Array(kind.details.enumerated()), id: \.offset) { _, detail in
                VStack(alignment: .leading, spacing: 2) {
                    Text(detail.target)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                    Text(detail.note).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
        .frame(width: 360, alignment: .leading)
    }
}
