import AppKit
import SwiftUI

// MARK: - 01. Clean Spatial Mosaic Pane

struct CleanPane: View {
    @ObservedObject var vm: CleanerViewModel
    let hasFolderAccess: Bool

    private var orderedCleanItems: [CleanupItem] {
        vm.items(in: .clean).sorted { lhs, rhs in
            if lhs.isAvailable != rhs.isAvailable { return lhs.isAvailable && !rhs.isAvailable }
            let lSize = vm.size(for: lhs)
            let rSize = vm.size(for: rhs)
            if lSize != rSize { return lSize > rSize }
            if lhs.kind == .xcode { return true }
            if rhs.kind == .xcode { return false }
            return lhs.kind.rawValue < rhs.kind.rawValue
        }
    }

    private var updateItems: [CleanupItem] {
        vm.items(in: .update)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: CruftTheme.gridGap) {
                let clean = orderedCleanItems
                let primaryTiles = Array(clean.prefix(9))
                let extraClean = Array(clean.dropFirst(9))

                if let hero = primaryTiles.first {
                    topMosaicBand(hero: hero, peers: Array(primaryTiles.dropFirst().prefix(4)))
                }

                let secondRow = Array(primaryTiles.dropFirst(5))
                if !secondRow.isEmpty {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: CruftTheme.gridGap), count: 4),
                        spacing: CruftTheme.gridGap
                    ) {
                        ForEach(secondRow) { item in
                            CleanMosaicTile(
                                item: item,
                                isEnabled: vm.binding(for: item).wrappedValue,
                                locked: vm.isRunning,
                                sizeState: vm.sizeState(for: item),
                                isCompact: true,
                                onToggle: { vm.binding(for: item).wrappedValue.toggle() }
                            )
                            .frame(height: 122)
                        }
                    }
                }

                if !extraClean.isEmpty || !updateItems.isEmpty {
                    HStack(alignment: .top, spacing: CruftTheme.gridGap) {
                        if !extraClean.isEmpty {
                            SurfaceCard(padding: 13) {
                                VStack(alignment: .leading, spacing: 9) {
                                    HStack {
                                        Text(String(localized: "clean.more.caches", defaultValue: "More toolchains & caches"))
                                            .font(.system(size: 11.5, weight: .bold))
                                            .foregroundStyle(CruftTheme.ink2)
                                        Spacer()
                                        Text(verbatim: "\(extraClean.filter { $0.isEnabled && $0.isAvailable }.count) / \(extraClean.count)")
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                            .foregroundStyle(CruftTheme.accentText)
                                    }
                                    LazyVGrid(
                                        columns: [GridItem(.adaptive(minimum: 150), spacing: 7)],
                                        spacing: 7
                                    ) {
                                        ForEach(extraClean) { item in
                                            CleanCompactChip(
                                                item: item,
                                                isEnabled: vm.binding(for: item).wrappedValue,
                                                locked: vm.isRunning,
                                                sizeState: vm.sizeState(for: item),
                                                onToggle: { vm.binding(for: item).wrappedValue.toggle() }
                                            )
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }

                        if !updateItems.isEmpty {
                            SurfaceCard(padding: 13) {
                                VStack(alignment: .leading, spacing: 9) {
                                    HStack {
                                        Text(CleanupCategory.update.title)
                                            .font(.system(size: 11.5, weight: .bold))
                                            .foregroundStyle(CruftTheme.ink2)
                                        Spacer()
                                        Text(verbatim: "\(updateItems.filter { $0.isEnabled && $0.isAvailable }.count) / \(updateItems.count)")
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                            .foregroundStyle(CruftTheme.ink3)
                                    }
                                    VStack(spacing: 7) {
                                        ForEach(updateItems) { item in
                                            CleanCompactChip(
                                                item: item,
                                                isEnabled: vm.binding(for: item).wrappedValue,
                                                locked: vm.isRunning,
                                                sizeState: vm.sizeState(for: item),
                                                onToggle: { vm.binding(for: item).wrappedValue.toggle() }
                                            )
                                        }
                                    }
                                }
                            }
                            .frame(width: 245)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 2)
            .padding(.bottom, 82)
        }
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
    }

    private func topMosaicBand(hero: CleanupItem, peers: [CleanupItem]) -> some View {
        HStack(spacing: CruftTheme.gridGap) {
            CleanMosaicTile(
                item: hero,
                isEnabled: vm.binding(for: hero).wrappedValue,
                locked: vm.isRunning,
                sizeState: vm.sizeState(for: hero),
                isHero: true,
                onToggle: { vm.binding(for: hero).wrappedValue.toggle() }
            )
            .frame(maxWidth: .infinity)
            .frame(height: 256)

            if !peers.isEmpty {
                let leftCol = Array(peers.prefix(2))
                let rightCol = Array(peers.dropFirst(2).prefix(2))

                VStack(spacing: CruftTheme.gridGap) {
                    ForEach(leftCol) { item in
                        CleanMosaicTile(
                            item: item,
                            isEnabled: vm.binding(for: item).wrappedValue,
                            locked: vm.isRunning,
                            sizeState: vm.sizeState(for: item),
                            onToggle: { vm.binding(for: item).wrappedValue.toggle() }
                        )
                        .frame(height: 123)
                    }
                }
                .frame(maxWidth: .infinity)

                if !rightCol.isEmpty {
                    VStack(spacing: CruftTheme.gridGap) {
                        ForEach(rightCol) { item in
                            CleanMosaicTile(
                                item: item,
                                isEnabled: vm.binding(for: item).wrappedValue,
                                locked: vm.isRunning,
                                sizeState: vm.sizeState(for: item),
                                onToggle: { vm.binding(for: item).wrappedValue.toggle() }
                            )
                            .frame(height: 123)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

// MARK: - 02. Build Products Spatial Scatter + Mosaic Pane

struct ProjectsPane: View {
    @ObservedObject var vm: ScanViewModel
    let roots: [String]
    let hasFolderAccess: Bool
    let requestFolderAccess: () -> Void

    @State private var selectedKind: String? = nil

    private var availableKinds: [String] {
        let counts = Dictionary(grouping: vm.items, by: \.artifactKind).mapValues(\.count)
        return counts.sorted { $0.value > $1.value }.prefix(4).map(\.key)
    }

    private var filteredItems: [ScanItem] {
        guard let selectedKind else { return vm.items }
        return vm.items.filter { $0.artifactKind == selectedKind }
    }

    var body: some View {
        if vm.isScanning {
            scanningView
        } else if !vm.hasScanned {
            EmptyStateView(
                icon: "shippingbox",
                title: String(localized: "scan.empty.title", defaultValue: "Start with a safe scan"),
                message: String(localized: "scan.empty.projects",
                                defaultValue: "Scans Works, Projects and Developer. Projects touched in the last 7 days aren’t ticked by default."),
                actionTitle: String(localized: "scan.scan", defaultValue: "Scan"),
                action: {
                    if hasFolderAccess { vm.scan(roots: roots) } else { requestFolderAccess() }
                }
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else if vm.items.isEmpty {
            EmptyStateView(
                icon: "checkmark.seal",
                title: String(localized: "scan.clean.title", defaultValue: "Nothing here"),
                message: String(localized: "projects.empty", defaultValue: "No build product directories found")
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else {
            HStack(spacing: CruftTheme.gridGap) {
                // Left: 2D Idle Days × Size Interactive Scatter Surface
                SurfaceCard(padding: 15) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Label(String(localized: "projects.scatter.title",
                                             defaultValue: "Idle days × footprint"),
                                      systemImage: "shippingbox")
                                    .font(.system(size: 14.5, weight: .heavy))
                                    .foregroundStyle(CruftTheme.ink)
                                Text(String(localized: "projects.subtitle",
                                            defaultValue: "Find dependency and build directories nobody has touched in a while"))
                                    .font(.system(size: 11))
                                    .foregroundStyle(CruftTheme.ink2)
                                    .lineLimit(1)
                            }
                            Spacer()
                            kindFilterBar
                        }

                        ProjectScatterCanvas(
                            items: filteredItems,
                            toneFor: { tone(for: $0) },
                            onToggle: { vm.toggle($0) }
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Right: Direct-on-Canvas Warm Ceramic Summary + Mosaic Tiles
                VStack(spacing: CruftTheme.gridGap) {
                    FocalCard(padding: 15) {
                        VStack(alignment: .leading, spacing: 9) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(String(localized: "projects.summary.selected",
                                                defaultValue: "Selected build products"))
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(CruftTheme.ink2)
                                    Text(byteString(vm.selectedBytes))
                                        .font(.system(size: 27, weight: .heavy, design: .monospaced))
                                        .foregroundStyle(CruftTheme.accentText)
                                }
                                Spacer()
                                SemanticPill(
                                    text: String(localized: "safety.trash", defaultValue: "Trash · Restorable"),
                                    icon: "checkmark.shield",
                                    style: .safe
                                )
                            }

                            stackedSelectedBar

                            HStack {
                                Text(String(localized: "projects.summary.counts",
                                            defaultValue: "\(vm.selectedCount) selected · \(max(0, vm.items.count - vm.selectedCount)) skipped"))
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(CruftTheme.ink2)
                                Spacer()
                                Text(byteString(vm.totalBytes))
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(CruftTheme.ink3)
                            }
                        }
                    }

                    ScrollView {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 8),
                                GridItem(.flexible(), spacing: 8),
                            ],
                            spacing: 8
                        ) {
                            ForEach(filteredItems) { item in
                                ProjectArtifactTile(
                                    item: item,
                                    tone: tone(for: item),
                                    onToggle: { vm.toggle(item.id) }
                                )
                                .frame(height: 106)
                            }
                        }
                        .padding(4)
                    }
                    .padding(-4)
                    .scrollContentBackground(.hidden)
                    .scrollIndicators(.hidden)
                }
                .frame(width: 390)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        }
    }

    private var kindFilterBar: some View {
        HStack(spacing: 3) {
            filterChip(title: String(localized: "common.all", defaultValue: "All"), kind: nil)
            ForEach(availableKinds, id: \.self) { kind in
                filterChip(title: kind, kind: kind)
            }
        }
        .padding(3)
        .background(CruftTheme.canvas, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(CruftTheme.border, lineWidth: 1)
        }
    }

    private func filterChip(title: String, kind: String?) -> some View {
        let active = selectedKind == kind
        return Button {
            selectedKind = kind
        } label: {
            Text(title)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(active ? CruftTheme.accentText : CruftTheme.ink2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    active ? CruftTheme.accentSoft : .clear,
                    in: RoundedRectangle(cornerRadius: 6.5, style: .continuous)
                )
        }
        .buttonStyle(.plain)
    }

    private var stackedSelectedBar: some View {
        let selected = vm.items.filter(\.isSelected)
        let total = max(1, vm.selectedBytes)
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                    .fill(CruftTheme.surface2)
                HStack(spacing: 2) {
                    ForEach(selected.prefix(8)) { item in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(tone(for: item).bar)
                            .frame(width: max(4, (geo.size.width - 3) * Double(item.size) / Double(total)))
                    }
                }
                .padding(1.5)
            }
        }
        .frame(height: 9)
    }

    private var scanningView: some View {
        SurfaceCard {
            VStack(spacing: 12) {
                ProgressView()
                Text(String(localized: "scan.scanning", defaultValue: "Scanning…"))
                    .foregroundStyle(CruftTheme.ink2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 76)
    }

    private func tone(for item: ScanItem) -> MosaicTone {
        if let idx = vm.items.firstIndex(where: { $0.id == item.id }) {
            return MosaicTone.forIndex(idx)
        }
        return .coral
    }
}

private struct ProjectScatterCanvas: View {
    let items: [ScanItem]
    let toneFor: (ScanItem) -> MosaicTone
    let onToggle: (String) -> Void

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let padL: CGFloat = 46
            let padR: CGFloat = 24
            let padT: CGFloat = 28
            let padB: CGFloat = 34
            let plotW = max(80, w - padL - padR)
            let plotH = max(80, h - padT - padB)

            let maxDays = max(30, items.map(\.daysAgo).max() ?? 60)
            let maxBytes = max(Int64(512_000_000), items.map(\.size).max() ?? Int64(1_000_000_000))
            let wallRatio = min(0.32, max(0.11, 7.0 / Double(maxDays)))
            let wallX = padL + plotW * wallRatio

            ZStack(alignment: .topLeading) {
                // 7-day active protected zone
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(MosaicTone.sage.bg.opacity(0.65))
                    .frame(width: max(0, wallX - padL), height: plotH)
                    .offset(x: padL, y: padT)

                Path { path in
                    path.move(to: CGPoint(x: wallX, y: padT))
                    path.addLine(to: CGPoint(x: wallX, y: padT + plotH))
                }
                .stroke(MosaicTone.sage.bar, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))

                Text(String(localized: "projects.scatter.protectedLine",
                            defaultValue: "← 7-day active protection"))
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(CruftTheme.pillSafeInk)
                    .offset(x: wallX + 8, y: padT + 4)

                // Horizontal gridlines
                ForEach(1...4, id: \.self) { step in
                    let frac = Double(step) / 4.0
                    let y = padT + plotH * (1 - frac)
                    let labelBytes = Int64(Double(maxBytes) * frac)
                    Path { p in
                        p.move(to: CGPoint(x: padL, y: y))
                        p.addLine(to: CGPoint(x: w - padR, y: y))
                    }
                    .stroke(CruftTheme.border.opacity(0.6), lineWidth: 1)

                    Text(byteString(labelBytes))
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(CruftTheme.ink3)
                        .frame(width: padL - 6, alignment: .trailing)
                        .offset(x: 0, y: y - 6)
                }

                // X-axis markers
                ForEach([0, maxDays / 2, maxDays], id: \.self) { day in
                    let x = padL + plotW * (Double(day) / Double(maxDays))
                    Text(day == 0
                         ? String(localized: "projects.scatter.today", defaultValue: "Today")
                         : String(localized: "projects.age.idle", defaultValue: "\(day)d ago"))
                        .font(.system(size: 9.5, design: .monospaced))
                        .foregroundStyle(CruftTheme.ink3)
                        .offset(x: min(w - 50, max(padL, x - 18)), y: h - 20)
                }

                // Interactive project bubbles (cap to top 16 for crispness)
                ForEach(Array(items.prefix(16))) { item in
                    let xFrac = min(1, Double(item.daysAgo) / Double(maxDays))
                    let yFrac = min(1, Double(item.size) / Double(maxBytes))
                    let radius = CGFloat(22 + yFrac * 24)
                    let cx = min(w - padR - radius, max(padL + radius, padL + plotW * xFrac))
                    let cy = min(padT + plotH - radius, max(padT + radius, padT + plotH * (1 - yFrac)))
                    let tone = toneFor(item)

                    ZStack {
                        Circle()
                            .fill(item.isSelected ? tone.bg : CruftTheme.surface)
                        Circle()
                            .stroke(
                                item.isSelected ? tone.border : MosaicTone.sage.bar,
                                style: StrokeStyle(lineWidth: item.isSelected ? 1.8 : 1.5, dash: item.isSelected ? [] : [4, 3])
                            )
                        VStack(spacing: 1) {
                            Text(item.projectName)
                                .font(.system(size: radius > 34 ? 10.5 : 9, weight: .bold))
                                .foregroundStyle(item.isSelected ? tone.ink : CruftTheme.ink)
                                .lineLimit(1)
                            Text(byteString(item.size))
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(item.isSelected ? tone.sub : CruftTheme.ink2)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 6)
                    }
                    .frame(width: radius * 2, height: radius * 2)
                    .position(x: cx, y: cy)
                    .onTapGesture { onToggle(item.id) }
                    .help("\(item.title) · \(byteString(item.size))")
                }
            }
        }
    }
}

// MARK: - 03. Installers Media-Deck Mosaic Pane

struct InstallersPane: View {
    @ObservedObject var vm: ScanViewModel
    let roots: [String]
    let hasFolderAccess: Bool
    let requestFolderAccess: () -> Void

    var body: some View {
        if vm.isScanning {
            SurfaceCard {
                VStack(spacing: 12) {
                    ProgressView()
                    Text(String(localized: "scan.scanning", defaultValue: "Scanning…"))
                        .foregroundStyle(CruftTheme.ink2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else if !vm.hasScanned {
            EmptyStateView(
                icon: "opticaldiscdrive",
                title: String(localized: "scan.empty.title", defaultValue: "Start with a safe scan"),
                message: String(localized: "scan.empty.installers",
                                defaultValue: "Scans your Downloads folder and the Desktop. Installers are always yours to pick one by one."),
                actionTitle: String(localized: "scan.scan", defaultValue: "Scan"),
                action: {
                    if hasFolderAccess { vm.scan(roots: roots) } else { requestFolderAccess() }
                }
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else if vm.items.isEmpty {
            EmptyStateView(
                icon: "checkmark.seal",
                title: String(localized: "scan.clean.title", defaultValue: "Nothing here"),
                message: String(localized: "installers.empty", defaultValue: "No .dmg / .pkg installers found")
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else {
            let olderBytes = vm.olderBytes(days: 30)
            let olderCount = vm.olderCount(days: 30)
            let oldRatio = vm.totalBytes > 0 ? Double(olderBytes) / Double(vm.totalBytes) : 0
            let allOldSelected = vm.allOlderSelected(days: 30)

            VStack(spacing: CruftTheme.gridGap) {
                // Top 3 Telemetry Cards
                HStack(spacing: CruftTheme.gridGap) {
                    FocalCard(padding: 14) {
                        VStack(alignment: .leading, spacing: 0) {
                            Label(String(localized: "installers.title", defaultValue: "Installers"),
                                  systemImage: "opticaldiscdrive")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(CruftTheme.ink2)
                            Spacer()
                            HStack(alignment: .lastTextBaseline) {
                                Text(byteString(vm.totalBytes))
                                    .font(.system(size: 26, weight: .heavy, design: .monospaced))
                                    .foregroundStyle(CruftTheme.accentText)
                                Spacer()
                                Text(String(localized: "installers.kpi.count",
                                            defaultValue: "\(vm.items.count) files"))
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(CruftTheme.ink2)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity)

                    SurfaceCard(padding: 14) {
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(String(localized: "installers.kpi.age", defaultValue: "Retention age"))
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundStyle(CruftTheme.ink)
                                Spacer()
                                Text(String(localized: "installers.kpi.olderPct",
                                            defaultValue: ">30d: \(Int((oldRatio * 100).rounded()))%"))
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(CruftTheme.pillWarnInk)
                            }
                            Spacer()
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(CruftTheme.surface2)
                                    HStack(spacing: 3) {
                                        if oldRatio > 0 {
                                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                .fill(MosaicTone.coral.bar)
                                                .frame(width: (geo.size.width - 4) * oldRatio)
                                        }
                                        if oldRatio < 1 {
                                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                .fill(MosaicTone.sky.bar)
                                        }
                                    }
                                    .padding(1.5)
                                }
                            }
                            .frame(height: 10)
                            Spacer()
                            HStack {
                                Text(verbatim: ">30d: \(byteString(olderBytes)) (\(olderCount))")
                                Spacer()
                                Text(verbatim: "<30d: \(byteString(max(0, vm.totalBytes - olderBytes)))")
                            }
                            .font(.system(size: 10.5, design: .monospaced))
                            .foregroundStyle(CruftTheme.ink2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .frame(maxWidth: .infinity)

                    AcrylicTileContainer(tone: .honey, isSelected: allOldSelected, padding: 14) {
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(String(localized: "installers.quick.title", defaultValue: "Quick select"))
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundStyle(allOldSelected ? MosaicTone.honey.ink : CruftTheme.ink)
                                Spacer()
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(allOldSelected ? MosaicTone.honey.ink : CruftTheme.ink3)
                            }
                            Spacer()
                            Text(String(localized: "installers.quick.older30",
                                        defaultValue: "Select installers older than 30 days"))
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundStyle(allOldSelected ? MosaicTone.honey.ink : CruftTheme.ink)
                            Text(String(localized: "installers.quick.hint",
                                        defaultValue: "Unchecked by default for safety"))
                                .font(.system(size: 10.5))
                                .foregroundStyle(allOldSelected ? MosaicTone.honey.sub : CruftTheme.ink2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { vm.toggleOlderThan(days: 30) }
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 102)
                .padding(.horizontal, 18)

                // Proportional Installer Mosaic
                ScrollView {
                    let hero = vm.items.first
                    let rest = Array(vm.items.dropFirst())
                    VStack(spacing: CruftTheme.gridGap) {
                        if let hero {
                            HStack(spacing: CruftTheme.gridGap) {
                                InstallerMosaicTile(
                                    item: hero,
                                    tone: .coral,
                                    isHero: true,
                                    onToggle: { vm.toggle(hero.id) }
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: 300)

                                if !rest.isEmpty {
                                    VStack(spacing: CruftTheme.gridGap) {
                                        InstallerMosaicTile(
                                            item: rest[0],
                                            tone: .sky,
                                            onToggle: { vm.toggle(rest[0].id) }
                                        )
                                        .frame(height: rest.count > 1 ? 150 : 300)

                                        if rest.count > 1 {
                                            HStack(spacing: CruftTheme.gridGap) {
                                                ForEach(Array(rest.dropFirst().prefix(2).enumerated()), id: \.element.id) { idx, item in
                                                    InstallerMosaicTile(
                                                        item: item,
                                                        tone: idx == 0 ? .iris : .sage,
                                                        onToggle: { vm.toggle(item.id) }
                                                    )
                                                    .frame(height: 140)
                                                }
                                            }
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }

                        if rest.count > 3 {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(), spacing: CruftTheme.gridGap),
                                    GridItem(.flexible(), spacing: CruftTheme.gridGap),
                                    GridItem(.flexible(), spacing: CruftTheme.gridGap),
                                ],
                                spacing: CruftTheme.gridGap
                            ) {
                                ForEach(Array(rest.dropFirst(3).enumerated()), id: \.element.id) { idx, item in
                                    InstallerMosaicTile(
                                        item: item,
                                        tone: MosaicTone.forIndex(idx + 4),
                                        onToggle: { vm.toggle(item.id) }
                                    )
                                    .frame(height: 136)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 2)
                    .padding(.bottom, 82)
                }
                .scrollContentBackground(.hidden)
                .scrollIndicators(.hidden)
            }
        }
    }
}

// MARK: - 04. App Cleanup Direct-on-Canvas Spatial Studio

struct ApplicationsPane: View {
    @ObservedObject var vm: AppCleanerViewModel
    let hasFolderAccess: Bool
    var focusSearchTick: Int = 0
    let requestFolderAccess: () -> Void
    @FocusState private var searchFocused: Bool

    var body: some View {
        if vm.isScanningApps {
            SurfaceCard {
                VStack(spacing: 12) {
                    ProgressView()
                    Text(String(localized: "apps.loading",
                                defaultValue: "Reading apps and the space they take…"))
                        .foregroundStyle(CruftTheme.ink2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else if !vm.hasScannedApps {
            EmptyStateView(
                icon: "app.badge.checkmark",
                title: String(localized: "apps.empty.title", defaultValue: "Build the app list first"),
                message: String(localized: "apps.empty.message",
                                defaultValue: "Reads /Applications and ~/Applications. Only files matched by an exact bundle ID are ticked by default."),
                actionTitle: String(localized: "apps.scan", defaultValue: "Scan apps"),
                action: {
                    if hasFolderAccess { vm.scanApps() } else { requestFolderAccess() }
                }
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else {
            let maxSize = vm.apps.map(\.size).max() ?? 1
            HStack(spacing: CruftTheme.gridGap) {
                // Left Search + App Rail
                VStack(spacing: 8) {
                    SurfaceCard(padding: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 12.5))
                                .foregroundStyle(CruftTheme.ink3)
                            TextField(
                                String(localized: "apps.search.prompt",
                                       defaultValue: "Search apps or bundle IDs"),
                                text: $vm.query
                            )
                            .textFieldStyle(.plain)
                            .font(.system(size: 12.5))
                            .focused($searchFocused)
                        }
                    }
                    .onChange(of: focusSearchTick) { _, _ in
                        searchFocused = true
                    }

                    if vm.filteredApps.isEmpty {
                        EmptyStateView(
                            icon: "magnifyingglass",
                            title: String(localized: "apps.nomatch.title", defaultValue: "No app matches"),
                            message: String(localized: "apps.nomatch.message",
                                            defaultValue: "Try a different name or bundle ID.")
                        )
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(Array(vm.filteredApps.enumerated()), id: \.element.id) { idx, app in
                                    AppRailCard(
                                        app: app,
                                        isSelected: vm.selectedApp?.id == app.id,
                                        maxSize: maxSize,
                                        tone: MosaicTone.forIndex(idx),
                                        onSelect: { vm.inspect(app) }
                                    )
                                }
                            }
                            .padding(3)
                        }
                        .padding(-3)
                        .scrollContentBackground(.hidden)
                        .scrollIndicators(.hidden)
                    }
                }
                .frame(width: 280)

                // Right Anatomy Header + 2-Column Frosted Related Files Grid
                if let app = vm.selectedApp {
                    appAnatomyDetail(for: app)
                } else {
                    EmptyStateView(
                        icon: "hand.tap",
                        title: String(localized: "apps.select.title", defaultValue: "Select an app to inspect"),
                        message: String(localized: "apps.subtitle",
                                        defaultValue: "Uninstall an app and review what it left in your home folder")
                    )
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
            .onChange(of: vm.apps.count) { _, _ in
                if vm.selectedApp == nil, let first = vm.filteredApps.first {
                    vm.inspect(first)
                }
            }
        }
    }

    private func appAnatomyDetail(for app: InstalledApplication) -> some View {
        let totalFootprint = vm.candidates.reduce(Int64(0)) { $0 + $1.size }
        let exactBytes = vm.candidates.filter { $0.confidence == .exact }.reduce(Int64(0)) { $0 + $1.size }
        let likelyBytes = vm.candidates.filter { $0.confidence != .exact }.reduce(Int64(0)) { $0 + $1.size }

        return VStack(spacing: CruftTheme.gridGap) {
            FocalCard(padding: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 13) {
                        AppIconView(path: app.path, size: 46)
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 8) {
                                Text(app.name)
                                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                                    .foregroundStyle(CruftTheme.ink)
                                SemanticPill(
                                    text: app.versionLabel,
                                    style: app.isChromePWA ? .accent : .muted
                                )
                            }
                            Text(app.bundleIdentifier.isEmpty
                                 ? String(localized: "appsheet.nobundleid",
                                          defaultValue: "No bundle ID was read; only the app itself is shown")
                                 : app.bundleIdentifier)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(app.bundleIdentifier.isEmpty ? CruftTheme.pillWarnInk : CruftTheme.ink2)
                                .textSelection(.enabled)
                        }
                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text(byteString(max(app.size, totalFootprint)))
                                .font(.system(size: 26, weight: .heavy, design: .monospaced))
                                .foregroundStyle(CruftTheme.accentText)
                            Button(String(localized: "appsheet.finder", defaultValue: "Show in Finder")) {
                                NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: app.path)])
                            }
                            .buttonStyle(CeramicButtonStyle())
                        }
                    }

                    if !vm.candidates.isEmpty {
                        GeometryReader { geo in
                            let sum = max(Int64(1), totalFootprint)
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(CruftTheme.surface2)
                                HStack(spacing: 3) {
                                    ForEach(vm.candidates) { item in
                                        let color = item.isApplication
                                            ? MosaicTone.coral.bar
                                            : (item.confidence == .exact ? MosaicTone.sage.bar : MosaicTone.honey.bar)
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(color)
                                            .opacity(item.isSelected ? 1 : 0.35)
                                            .frame(width: max(6, (geo.size.width - 4) * Double(item.size) / Double(sum)))
                                    }
                                }
                                .padding(1.5)
                            }
                        }
                        .frame(height: 12)

                        HStack(spacing: 16) {
                            Label(
                                String(localized: "appsheet.legend.exact", defaultValue: "Exact matches are ticked")
                                    + " · \(byteString(exactBytes))",
                                systemImage: "checkmark.shield"
                            )
                            .foregroundStyle(CruftTheme.pillSafeInk)
                            if likelyBytes > 0 {
                                Label(
                                    String(localized: "appsheet.legend.name", defaultValue: "Name matches need confirming")
                                        + " · \(byteString(likelyBytes))",
                                    systemImage: "exclamationmark.triangle"
                                )
                                .foregroundStyle(CruftTheme.pillWarnInk)
                            }
                        }
                        .font(.system(size: 11, weight: .semibold))
                    }
                }
            }

            if vm.isScanningRelated {
                SurfaceCard {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text(String(localized: "appsheet.matching", defaultValue: "Matching related files…"))
                            .foregroundStyle(CruftTheme.ink2)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                ScrollView {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: CruftTheme.gridGap),
                            GridItem(.flexible(), spacing: CruftTheme.gridGap),
                        ],
                        spacing: CruftTheme.gridGap
                    ) {
                        ForEach(vm.candidates) { item in
                            AppRelatedTile(item: item) { vm.toggle(item.id) }
                                .frame(height: 148)
                        }
                    }
                    .padding(4)
                }
                .padding(-4)
                .scrollContentBackground(.hidden)
                .scrollIndicators(.hidden)
            }
        }
    }
}

// MARK: - 05. Background Apps Telemetry + 3-Column Swimlanes

struct BackgroundPane: View {
    @ObservedObject var vm: BTMViewModel
    let hasFolderAccess: Bool
    var focusSearchTick: Int = 0
    let requestFolderAccess: () -> Void
    @FocusState private var searchFocused: Bool

    var body: some View {
        if vm.isLoading {
            SurfaceCard {
                VStack(spacing: 12) {
                    ProgressView()
                    Text(String(localized: "btm.loading",
                                defaultValue: "Reading the system’s background activity…"))
                        .foregroundStyle(CruftTheme.ink2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else if !vm.hasLoaded {
            EmptyStateView(
                icon: "waveform.path.ecg",
                title: String(localized: "btm.empty.title", defaultValue: "See what runs in the background"),
                message: String(localized: "btm.empty.message",
                                defaultValue: "The data comes from sfltool dumpbtm. This pane only observes; it never edits the system’s records."),
                actionTitle: String(localized: "btm.load", defaultValue: "Read"),
                action: {
                    if hasFolderAccess { vm.load() } else { requestFolderAccess() }
                }
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        } else {
            let disabledCount = max(0, vm.items.count - vm.enabledCount)

            VStack(spacing: CruftTheme.gridGap) {
                // Top 4 Telemetry KPI Tiles
                HStack(spacing: CruftTheme.gridGap) {
                    AcrylicTileContainer(tone: .sage, isSelected: true, padding: 13) {
                        VStack(alignment: .leading) {
                            HStack {
                                Text(String(localized: "btm.enabled", defaultValue: "Enabled"))
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(MosaicTone.sage.sub)
                                Spacer()
                                Image(systemName: "waveform.path.ecg")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(MosaicTone.sage.sub)
                            }
                            Spacer()
                            Text(verbatim: "\(vm.enabledCount)")
                                .font(.system(size: 27, weight: .heavy, design: .monospaced))
                                .foregroundStyle(MosaicTone.sage.ink)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity)

                    SurfaceCard(padding: 13) {
                        VStack(alignment: .leading) {
                            Text(String(localized: "btm.disabled", defaultValue: "Disabled"))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(CruftTheme.ink2)
                            Spacer()
                            Text(verbatim: "\(disabledCount)")
                                .font(.system(size: 27, weight: .heavy, design: .monospaced))
                                .foregroundStyle(CruftTheme.ink2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity)

                    AcrylicTileContainer(tone: .honey, isSelected: true, padding: 13) {
                        VStack(alignment: .leading) {
                            HStack {
                                Text(String(localized: "btm.orphanonly",
                                            defaultValue: "Stale only (\(vm.orphanCount))"))
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(MosaicTone.honey.sub)
                                Spacer()
                                Image(systemName: vm.orphanOnly ? "line.3.horizontal.decrease.circle.fill" : "link.badge.plus")
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundStyle(MosaicTone.honey.ink)
                            }
                            Spacer()
                            Text(verbatim: "\(vm.orphanCount)")
                                .font(.system(size: 27, weight: .heavy, design: .monospaced))
                                .foregroundStyle(MosaicTone.honey.ink)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .overlay {
                        if vm.orphanOnly {
                            RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous)
                                .stroke(MosaicTone.honey.bar, lineWidth: 2)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { vm.orphanOnly.toggle() }
                    .frame(maxWidth: .infinity)

                    FocalCard(padding: 13) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(CruftTheme.ink3)
                                TextField(
                                    String(localized: "btm.search.prompt",
                                           defaultValue: "Search names, developers, bundle IDs"),
                                    text: $vm.query
                                )
                                .textFieldStyle(.plain)
                                .font(.system(size: 12))
                                .focused($searchFocused)
                            }
                            .onChange(of: focusSearchTick) { _, _ in
                                searchFocused = true
                            }
                            Spacer()
                            Text(String(localized: "btm.subtitle",
                                        defaultValue: "A read-only look at login items, agents, daemons and stale records"))
                                .font(.system(size: 10.5))
                                .foregroundStyle(CruftTheme.ink2)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 92)

                if vm.filtered.isEmpty {
                    EmptyStateView(
                        icon: "checkmark.seal",
                        title: String(localized: "btm.nomatch.title", defaultValue: "No matches"),
                        message: String(localized: "btm.nomatch.message",
                                        defaultValue: "Clear the search or turn off the stale filter.")
                    )
                } else {
                    HStack(spacing: CruftTheme.gridGap) {
                        ForEach(BTMSwimlane.allCases) { lane in
                            let laneItems = vm.filtered.filter { $0.swimlane == lane }
                            let laneOrphans = laneItems.filter(\.isOrphaned).count
                            SurfaceCard(padding: 13) {
                                VStack(alignment: .leading, spacing: 9) {
                                    HStack {
                                        Text(lane.title)
                                            .font(.system(size: 12.5, weight: .heavy))
                                            .foregroundStyle(CruftTheme.ink)
                                        Spacer()
                                        if laneOrphans > 0 {
                                            SemanticPill(
                                                text: "\(laneOrphans) " + String(localized: "btm.stale", defaultValue: "Stale"),
                                                style: .warn
                                            )
                                        }
                                        SemanticPill(text: "\(laneItems.count)", style: .muted)
                                    }
                                    Divider()
                                    ScrollView {
                                        LazyVStack(spacing: 8) {
                                            ForEach(laneItems) { BTMSignalCard(item: $0) }
                                        }
                                    }
                                    .scrollContentBackground(.hidden)
                                    .scrollIndicators(.hidden)
                                }
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 76)
        }
    }
}

// MARK: - 06. Restore History Vault Pane

struct HistoryPane: View {
    @ObservedObject var store: DeletionHistoryStore
    let hasFolderAccess: Bool
    let requestFolderAccess: () -> Void

    private var totalItemsCount: Int {
        store.batches.reduce(0) { $0 + $1.items.count }
    }

    private var recoverableItemsCount: Int {
        guard hasFolderAccess else { return 0 }
        return store.batches.reduce(0) { $0 + store.recoverableCount(in: $1) }
    }

    var body: some View {
        VStack(spacing: CruftTheme.gridGap) {
            if store.batches.isEmpty {
                EmptyStateView(
                    icon: "clock.badge.checkmark",
                    title: String(localized: "history.empty.title", defaultValue: "No restore points yet"),
                    message: String(localized: "history.empty.message",
                                    defaultValue: "Once build products, installers, apps and file-based cleanups go to the Trash, they leave a restore point here.")
                )
                .padding(.horizontal, 18)
                .padding(.bottom, 76)
            } else {
                // Top Vault Hero
                HStack(spacing: CruftTheme.gridGap) {
                    AcrylicTileContainer(tone: .sage, isSelected: true, padding: 18) {
                        HStack(spacing: 18) {
                            RetentionRingView(
                                ratio: totalItemsCount > 0 ? Double(recoverableItemsCount) / Double(totalItemsCount) : 0,
                                size: 70
                            )
                            VStack(alignment: .leading, spacing: 3) {
                                Label(String(localized: "history.title", defaultValue: "Restore history"),
                                      systemImage: "checkmark.shield")
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundStyle(MosaicTone.sage.sub)
                                Text(hasFolderAccess
                                     ? byteString(store.recoverableBytes)
                                     : String(localized: "history.metric.needauth", defaultValue: "Needs access"))
                                    .font(.system(size: 28, weight: .heavy, design: .monospaced))
                                    .foregroundStyle(MosaicTone.sage.ink)
                                Text(String(localized: "history.subtitle",
                                            defaultValue: "Move items still in the Trash back where they came from"))
                                    .font(.system(size: 11))
                                    .foregroundStyle(MosaicTone.sage.sub)
                                    .lineLimit(1)
                            }
                            Spacer()
                        }
                    }
                    .frame(maxWidth: .infinity)

                    SurfaceCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(String(localized: "history.vault.batches", defaultValue: "Recorded restore points"))
                                    .font(.system(size: 12.5, weight: .bold))
                                    .foregroundStyle(CruftTheme.ink)
                                Spacer()
                                Text(verbatim: "\(store.batches.count)")
                                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(CruftTheme.ink3)
                            }
                            Spacer()
                            if !store.statusMessage.isEmpty {
                                Text(store.statusMessage)
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(CruftTheme.pillSafeInk)
                                    .lineLimit(2)
                            } else {
                                Text(String(localized: "history.confirm.message",
                                            defaultValue: "If a file of the same name is already there, Cruft keeps the existing file and skips that item."))
                                    .font(.system(size: 11))
                                    .foregroundStyle(CruftTheme.ink2)
                                    .lineLimit(2)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    }
                    .frame(width: 340)
                }
                .frame(height: 132)
                .padding(.horizontal, 18)

                // 3-Column Snapshot Deck
                ScrollView {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: CruftTheme.gridGap),
                            GridItem(.flexible(), spacing: CruftTheme.gridGap),
                            GridItem(.flexible(), spacing: CruftTheme.gridGap),
                        ],
                        spacing: CruftTheme.gridGap
                    ) {
                        ForEach(store.batches) { batch in
                            HistorySnapshotCard(
                                store: store,
                                batch: batch,
                                hasFolderAccess: hasFolderAccess,
                                requestFolderAccess: requestFolderAccess
                            )
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 2)
                    .padding(.bottom, 82)
                }
                .scrollContentBackground(.hidden)
                .scrollIndicators(.hidden)
            }
        }
        .onAppear {
            if hasFolderAccess { store.refreshAvailability() }
        }
    }
}

struct HistorySnapshotCard: View {
    @ObservedObject var store: DeletionHistoryStore
    let batch: DeletionBatch
    let hasFolderAccess: Bool
    let requestFolderAccess: () -> Void

    @State private var showRestoreConfirm = false

    private var recoverable: Int { store.recoverableCount(in: batch) }
    private var alive: Bool { !hasFolderAccess || recoverable > 0 }
    private var integrity: Double {
        guard !batch.items.isEmpty else { return 0 }
        return Double(recoverable) / Double(batch.items.count)
    }

    var body: some View {
        Group {
            if alive {
                SurfaceCard(padding: 16) { cardContent }
            } else {
                AcrylicTileContainer(tone: .sage, isSelected: false, padding: 16) { cardContent }
            }
        }
        .confirmationDialog(
            String(localized: "history.confirm.title", defaultValue: "Restore to the original location?"),
            isPresented: $showRestoreConfirm,
            titleVisibility: .visible
        ) {
            Button(String(localized: "history.confirm.restore",
                          defaultValue: "Restore \(recoverable) items")) {
                Task { await store.restore(batch) }
            }
            Button(String(localized: "common.cancel", defaultValue: "Cancel"), role: .cancel) {}
        } message: {
            Text(String(localized: "history.confirm.message",
                        defaultValue: "If a file of the same name is already there, Cruft keeps the existing file and skips that item."))
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SemanticPill(
                    text: hasFolderAccess
                        ? String(localized: "history.recoverable",
                                 defaultValue: "\(recoverable) of \(batch.items.count) can be restored")
                        : String(localized: "history.needauth",
                                 defaultValue: "Grant access to check what can be restored"),
                    icon: alive ? "checkmark.shield" : "trash",
                    style: alive ? .safe : .muted
                )
                Spacer()
                Text(batch.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(CruftTheme.ink3)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(batch.displayTitle)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(CruftTheme.ink)
                Text(byteString(batch.totalBytes))
                    .font(.system(size: 26, weight: .heavy, design: .monospaced))
                    .foregroundStyle(alive ? CruftTheme.accentText : CruftTheme.ink3)
            }

            Text(batch.displayTasks.joined(separator: " · "))
                .font(.system(size: 11))
                .foregroundStyle(CruftTheme.ink2)
                .lineLimit(2)

            Spacer(minLength: 8)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(String(localized: "history.trash.integrity", defaultValue: "Trash integrity"))
                        .font(.system(size: 10.5))
                        .foregroundStyle(CruftTheme.ink2)
                    Spacer()
                    Text(verbatim: "\(recoverable) / \(batch.items.count)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(alive ? CruftTheme.pillSafeInk : CruftTheme.ink3)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(CruftTheme.surface2)
                        Capsule()
                            .fill(alive ? MosaicTone.sage.bar : CruftTheme.ink3)
                            .frame(width: geo.size.width * integrity)
                    }
                }
                .frame(height: 5.5)
            }
            .padding(10)
            .background(CruftTheme.canvas, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(CruftTheme.border, lineWidth: 1)
            }

            HStack(spacing: 8) {
                if alive {
                    Button {
                        if hasFolderAccess { showRestoreConfirm = true } else { requestFolderAccess() }
                    } label: {
                        Label(String(localized: "history.restore", defaultValue: "Restore"),
                              systemImage: "arrow.uturn.backward")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SafeActionButtonStyle())
                    .disabled((hasFolderAccess && recoverable == 0) || store.isRestoring)

                    Menu {
                        Button(String(localized: "history.forget", defaultValue: "Remove the record only")) {
                            store.forget(batch)
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 28, height: 30)
                    }
                    .menuStyle(.borderlessButton)
                    .frame(width: 28)
                } else {
                    Button {
                        store.forget(batch)
                    } label: {
                        Text(String(localized: "history.forget", defaultValue: "Remove the record only"))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(CeramicButtonStyle())
                }
            }
        }
        .frame(minHeight: 230, alignment: .topLeading)
    }
}
