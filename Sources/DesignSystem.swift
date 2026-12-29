import AppKit
import SwiftUI

// MARK: - Adaptive Color Helpers

private extension Color {
    static func adaptive(
        light: (Double, Double, Double, Double),
        dark: (Double, Double, Double, Double)
    ) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: c.3)
        })
    }

    static func adaptive(
        light: (Double, Double, Double),
        dark: (Double, Double, Double)
    ) -> Color {
        adaptive(
            light: (light.0, light.1, light.2, 1.0),
            dark: (dark.0, dark.1, dark.2, 1.0)
        )
    }
}

// MARK: - 12-Tone OKLCH Frosted Acrylic Spectrum (Dose-inspired)

enum MosaicTone: Int, CaseIterable, Hashable {
    case coral
    case peach
    case honey
    case pear
    case sage
    case mint
    case aqua
    case sky
    case iris
    case lavender
    case orchid
    case rose

    static func forIndex(_ index: Int) -> MosaicTone {
        let all = Self.allCases
        return all[abs(index) % all.count]
    }

    var bg: Color {
        switch self {
        case .coral:    return .adaptive(light: (1.0000, 0.8405, 0.8140), dark: (0.2358, 0.1220, 0.1076))
        case .peach:    return .adaptive(light: (0.9999, 0.8736, 0.7887), dark: (0.2224, 0.1380, 0.0768))
        case .honey:    return .adaptive(light: (0.9709, 0.9085, 0.7744), dark: (0.2003, 0.1580, 0.0606))
        case .pear:     return .adaptive(light: (0.8970, 0.9272, 0.7988), dark: (0.1514, 0.1684, 0.0813))
        case .sage:     return .adaptive(light: (0.8242, 0.9353, 0.8487), dark: (0.0922, 0.1718, 0.1142))
        case .mint:     return .adaptive(light: (0.7990, 0.9362, 0.9047), dark: (0.0631, 0.1753, 0.1550))
        case .aqua:     return .adaptive(light: (0.7893, 0.9285, 0.9541), dark: (0.0554, 0.1714, 0.1907))
        case .sky:      return .adaptive(light: (0.8062, 0.9095, 0.9916), dark: (0.0846, 0.1633, 0.2215))
        case .iris:     return .adaptive(light: (0.8532, 0.8876, 0.9993), dark: (0.1272, 0.1495, 0.2320))
        case .lavender: return .adaptive(light: (0.9154, 0.8702, 0.9814), dark: (0.1710, 0.1348, 0.2173))
        case .orchid:   return .adaptive(light: (0.9710, 0.8539, 0.9324), dark: (0.2091, 0.1240, 0.1845))
        case .rose:     return .adaptive(light: (1.0000, 0.8488, 0.8756), dark: (0.2277, 0.1189, 0.1432))
        }
    }

    var border: Color {
        switch self {
        case .coral:    return .adaptive(light: (0.9594, 0.6726, 0.6326), dark: (0.4458, 0.2319, 0.2062))
        case .peach:    return .adaptive(light: (0.9257, 0.7199, 0.5778), dark: (0.4304, 0.2693, 0.1497))
        case .honey:    return .adaptive(light: (0.8809, 0.7663, 0.5389), dark: (0.3991, 0.3085, 0.1096))
        case .pear:     return .adaptive(light: (0.7567, 0.8032, 0.5890), dark: (0.2891, 0.3218, 0.1431))
        case .sage:     return .adaptive(light: (0.6280, 0.8176, 0.6740), dark: (0.1747, 0.3319, 0.2208))
        case .mint:     return .adaptive(light: (0.5767, 0.8198, 0.7686), dark: (0.0942, 0.3357, 0.2965))
        case .aqua:     return .adaptive(light: (0.5632, 0.8108, 0.8555), dark: (0.0876, 0.3388, 0.3777))
        case .sky:      return .adaptive(light: (0.6119, 0.7867, 0.9226), dark: (0.1565, 0.3188, 0.4352))
        case .iris:     return .adaptive(light: (0.7010, 0.7552, 0.9390), dark: (0.2496, 0.2915, 0.4525))
        case .lavender: return .adaptive(light: (0.7992, 0.7224, 0.9057), dark: (0.3347, 0.2630, 0.4241))
        case .orchid:   return .adaptive(light: (0.8870, 0.6944, 0.8268), dark: (0.4013, 0.2393, 0.3557))
        case .rose:     return .adaptive(light: (0.9299, 0.6864, 0.7336), dark: (0.4339, 0.2308, 0.2776))
        }
    }

    var ink: Color {
        switch self {
        case .coral:    return .adaptive(light: (0.3828, 0.1152, 0.0944), dark: (0.9657, 0.8899, 0.8737))
        case .peach:    return .adaptive(light: (0.3570, 0.1725, 0.0164), dark: (0.9560, 0.8967, 0.8545))
        case .honey:    return .adaptive(light: (0.3132, 0.2057, 0.0000), dark: (0.9478, 0.9196, 0.8588))
        case .pear:     return .adaptive(light: (0.1914, 0.2290, 0.0280), dark: (0.9031, 0.9173, 0.8595))
        case .sage:     return .adaptive(light: (0.0046, 0.2088, 0.1012), dark: (0.8729, 0.9253, 0.8839))
        case .mint:     return .adaptive(light: (0.0000, 0.2198, 0.1893), dark: (0.8619, 0.9256, 0.9104))
        case .aqua:     return .adaptive(light: (0.0000, 0.2221, 0.2671), dark: (0.8586, 0.9233, 0.9352))
        case .sky:      return .adaptive(light: (0.0000, 0.2007, 0.3310), dark: (0.8659, 0.9172, 0.9584))
        case .iris:     return .adaptive(light: (0.1427, 0.1705, 0.3457), dark: (0.8898, 0.9075, 0.9637))
        case .lavender: return .adaptive(light: (0.2348, 0.1521, 0.3274), dark: (0.9197, 0.8974, 0.9533))
        case .orchid:   return .adaptive(light: (0.3150, 0.1302, 0.2686), dark: (0.9466, 0.8902, 0.9274))
        case .rose:     return .adaptive(light: (0.3664, 0.1217, 0.1833), dark: (0.9647, 0.8869, 0.8977))
        }
    }

    var sub: Color {
        switch self {
        case .coral:    return .adaptive(light: (0.4972, 0.2728, 0.2450), dark: (0.8065, 0.6708, 0.6420))
        case .peach:    return .adaptive(light: (0.4722, 0.3148, 0.2056), dark: (0.8048, 0.6944, 0.6200))
        case .honey:    return .adaptive(light: (0.4303, 0.3402, 0.1839), dark: (0.7843, 0.7246, 0.6081))
        case .pear:     return .adaptive(light: (0.3170, 0.3541, 0.2012), dark: (0.7089, 0.7337, 0.6275))
        case .sage:     return .adaptive(light: (0.1933, 0.3402, 0.2429), dark: (0.6395, 0.7358, 0.6609))
        case .mint:     return .adaptive(light: (0.1551, 0.3525, 0.3217), dark: (0.6129, 0.7379, 0.7095))
        case .aqua:     return .adaptive(light: (0.1494, 0.3570, 0.3967), dark: (0.6064, 0.7332, 0.7566))
        case .sky:      return .adaptive(light: (0.1953, 0.3385, 0.4526), dark: (0.6266, 0.7208, 0.7955))
        case .iris:     return .adaptive(light: (0.2787, 0.3124, 0.4670), dark: (0.6704, 0.7031, 0.8099))
        case .lavender: return .adaptive(light: (0.3644, 0.2991, 0.4484), dark: (0.7274, 0.6839, 0.7903))
        case .orchid:   return .adaptive(light: (0.4451, 0.2839, 0.3986), dark: (0.7800, 0.6683, 0.7436))
        case .rose:     return .adaptive(light: (0.4827, 0.2737, 0.3139), dark: (0.8089, 0.6634, 0.6853))
        }
    }

    var bar: Color {
        switch self {
        case .coral:    return .adaptive(light: (0.8805, 0.3545, 0.3066), dark: (0.9150, 0.4721, 0.4213))
        case .peach:    return .adaptive(light: (0.8262, 0.4677, 0.1971), dark: (0.8770, 0.5588, 0.3201))
        case .honey:    return .adaptive(light: (0.7400, 0.5490, 0.1155), dark: (0.8074, 0.6434, 0.2914))
        case .pear:     return .adaptive(light: (0.4783, 0.5398, 0.1380), dark: (0.5968, 0.6581, 0.3247))
        case .sage:     return .adaptive(light: (0.1564, 0.5108, 0.2884), dark: (0.3705, 0.6748, 0.4608))
        case .mint:     return .adaptive(light: (0.0000, 0.5260, 0.4549), dark: (0.2425, 0.6928, 0.6187))
        case .aqua:     return .adaptive(light: (0.0000, 0.5253, 0.6055), dark: (0.1868, 0.6926, 0.7688))
        case .sky:      return .adaptive(light: (0.0130, 0.4841, 0.7310), dark: (0.3366, 0.6533, 0.8790))
        case .iris:     return .adaptive(light: (0.3533, 0.4274, 0.7578), dark: (0.5325, 0.6130, 0.9225))
        case .lavender: return .adaptive(light: (0.5345, 0.3827, 0.7097), dark: (0.6961, 0.5583, 0.8679))
        case .orchid:   return .adaptive(light: (0.6930, 0.3472, 0.6034), dark: (0.8278, 0.5096, 0.7385))
        case .rose:     return .adaptive(light: (0.7797, 0.3297, 0.4361), dark: (0.8848, 0.4773, 0.5604))
        }
    }
}

// MARK: - Core Theme Tokens

enum CruftTheme {
    // Brand Coral
    static let coral = Color(red: 255 / 255, green: 103 / 255, blue: 77 / 255)
    static let coralLight = Color(red: 255 / 255, green: 150 / 255, blue: 92 / 255)
    static let accentGradient = LinearGradient(
        colors: [accentSolid, accentDeep],
        startPoint: .top,
        endPoint: .bottom
    )

    // Warm Morning Paper (Light) & Warm Espresso-Slate Studio (Dark)
    static let canvas = Color.adaptive(light: (0.9711, 0.9564, 0.9326), dark: (0.0894, 0.0682, 0.0558))
    static let surface = Color.adaptive(light: (0.9968, 0.9886, 0.9753), dark: (0.1284, 0.1028, 0.0866))
    static let surface2 = Color.adaptive(light: (0.9397, 0.9157, 0.8829), dark: (0.1681, 0.1392, 0.1212))
    static let surfaceWarm = Color.adaptive(light: (0.9684, 0.9197, 0.8850), dark: (0.1700, 0.1208, 0.1000))
    static let dockBackground = Color.adaptive(light: (0.9968, 0.9886, 0.9753, 0.90), dark: (0.1450, 0.1180, 0.1020, 0.92))

    static let border = Color.adaptive(light: (0.8480, 0.8212, 0.7874), dark: (0.2176, 0.1874, 0.1686))
    static let borderStrong = Color.adaptive(light: (0.7795, 0.7439, 0.7021), dark: (0.2829, 0.2468, 0.2243))
    static let glint = Color.adaptive(light: (1.0, 1.0, 1.0, 0.82), dark: (1.0, 1.0, 1.0, 0.09))
    static let hatchStroke = Color.adaptive(light: (0.58, 0.54, 0.49, 0.11), dark: (0.92, 0.89, 0.85, 0.055))
    static let pillOnTileBg = Color.adaptive(light: (1.0, 1.0, 1.0, 0.58), dark: (0.07, 0.06, 0.05, 0.36))

    // Typography Ink
    static let ink = Color.adaptive(light: (0.1531, 0.1186, 0.1014), dark: (0.9324, 0.9119, 0.8879))
    static let ink2 = Color.adaptive(light: (0.3581, 0.3204, 0.2970), dark: (0.6762, 0.6454, 0.6162))
    static let ink3 = Color.adaptive(light: (0.5227, 0.4900, 0.4649), dark: (0.4841, 0.4564, 0.4353))

    // Primary Action Accent
    static let accentSolid = Color.adaptive(light: (0.8963, 0.3270, 0.2304), dark: (0.9088, 0.4340, 0.3467))
    static let accentDeep = Color.adaptive(light: (0.7566, 0.2241, 0.1650), dark: (0.7569, 0.3244, 0.2650))
    static let accentOnSolid = Color.adaptive(light: (1.0000, 0.9849, 0.9780), dark: (0.0973, 0.0576, 0.0493))
    static let accentText = Color.adaptive(light: (0.6871, 0.1922, 0.1385), dark: (0.9816, 0.5622, 0.4650))
    static let accentSoft = Color.adaptive(light: (1.0000, 0.8846, 0.8548), dark: (0.2462, 0.1362, 0.1104))
    static let accentBorder = Color.adaptive(light: (0.9651, 0.6910, 0.6344), dark: (0.4802, 0.2477, 0.2032))

    // Semantic Pills
    static let pillSafeBg = Color.adaptive(light: (0.8028, 0.9344, 0.8522), dark: (0.0930, 0.1948, 0.1382))
    static let pillSafeInk = Color.adaptive(light: (0.0000, 0.2744, 0.1488), dark: (0.5833, 0.8366, 0.6872))
    static let pillInfoBg = Color.adaptive(light: (0.8133, 0.9113, 0.9894), dark: (0.0907, 0.1796, 0.2449))
    static let pillInfoInk = Color.adaptive(light: (0.0000, 0.2519, 0.4197), dark: (0.5829, 0.7970, 0.9613))
    static let pillWarnBg = Color.adaptive(light: (0.9990, 0.8918, 0.7426), dark: (0.2357, 0.1643, 0.0617))
    static let pillWarnInk = Color.adaptive(light: (0.4181, 0.2274, 0.0000), dark: (0.9349, 0.7625, 0.5138))

    static let tileRadius: CGFloat = 16
    static let gridGap: CGFloat = 10
}

func byteString(_ bytes: Int64) -> String {
    guard bytes > 0 else { return "0 KB" }
    return ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
}

// MARK: - Surface & Pattern Primitives

struct BlueprintHatchOverlay: View {
    var spacing: CGFloat = 14
    var lineWidth: CGFloat = 5

    var body: some View {
        Canvas { context, size in
            let span = size.width + size.height
            var x: CGFloat = -size.height
            var path = Path()
            while x < span {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: 0))
                x += spacing
            }
            context.stroke(path, with: .color(CruftTheme.hatchStroke), lineWidth: lineWidth)
        }
        .allowsHitTesting(false)
    }
}

struct SurfaceCard<Content: View>: View {
    var padding: CGFloat = 16
    private let content: Content

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(CruftTheme.surface, in: RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous)
                    .stroke(CruftTheme.border, lineWidth: 1)
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous)
                    .stroke(CruftTheme.glint, lineWidth: 1)
                    .mask(
                        LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)
                    )
                    .allowsHitTesting(false)
            }
    }
}

struct FocalCard<Content: View>: View {
    var padding: CGFloat = 16
    private let content: Content

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(CruftTheme.surfaceWarm, in: RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous)
                    .stroke(CruftTheme.borderStrong, lineWidth: 1)
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous)
                    .stroke(CruftTheme.glint, lineWidth: 1.2)
                    .mask(
                        LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)
                    )
                    .allowsHitTesting(false)
            }
    }
}

struct AcrylicTileContainer<Content: View>: View {
    let tone: MosaicTone
    let isSelected: Bool
    var padding: CGFloat = 14
    private let content: Content

    init(
        tone: MosaicTone,
        isSelected: Bool,
        padding: CGFloat = 14,
        @ViewBuilder content: () -> Content
    ) {
        self.tone = tone
        self.isSelected = isSelected
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: CruftTheme.tileRadius, style: .continuous)
        ZStack {
            if isSelected {
                shape.fill(tone.bg)
                shape.fill(
                    LinearGradient(
                        colors: [CruftTheme.glint.opacity(0.65), .clear],
                        startPoint: .top,
                        endPoint: UnitPoint(x: 0.5, y: 0.34)
                    )
                )
            } else {
                shape.fill(CruftTheme.surface)
                BlueprintHatchOverlay()
                    .clipShape(shape)
            }

            content
                .padding(padding)
        }
        .clipShape(shape)
        .overlay {
            if isSelected {
                shape.stroke(tone.border, lineWidth: 1)
            } else {
                shape.stroke(
                    CruftTheme.borderStrong,
                    style: StrokeStyle(lineWidth: 1.25, dash: [5, 4])
                )
            }
        }
        .shadow(
            color: isSelected ? Color.black.opacity(0.035) : .clear,
            radius: 4,
            x: 0,
            y: 1.5
        )
    }
}

// MARK: - Semantic Pills & Gauges

enum PillTone {
    case onTile(MosaicTone)
    case safe
    case info
    case warn
    case muted
    case accent
}

struct SemanticPill: View {
    let text: String
    var icon: String? = nil
    let style: PillTone

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 9.5, weight: .bold))
            }
            Text(text)
                .font(.system(size: 10, weight: .bold))
                .lineLimit(1)
        }
        .foregroundStyle(fgColor)
        .padding(.horizontal, 8)
        .padding(.vertical, 3.5)
        .background(bgColor, in: Capsule())
    }

    private var bgColor: Color {
        switch style {
        case .onTile: return CruftTheme.pillOnTileBg
        case .safe: return CruftTheme.pillSafeBg
        case .info: return CruftTheme.pillInfoBg
        case .warn: return CruftTheme.pillWarnBg
        case .muted: return CruftTheme.surface2
        case .accent: return CruftTheme.accentSoft
        }
    }

    private var fgColor: Color {
        switch style {
        case .onTile(let tone): return tone.ink
        case .safe: return CruftTheme.pillSafeInk
        case .info: return CruftTheme.pillInfoInk
        case .warn: return CruftTheme.pillWarnInk
        case .muted: return CruftTheme.ink2
        case .accent: return CruftTheme.accentText
        }
    }
}

struct RetentionRingView: View {
    let ratio: Double
    let size: CGFloat
    var lineWidth: CGFloat = 6.5
    var accent: Color = MosaicTone.sage.bar
    var track: Color = CruftTheme.pillOnTileBg
    var labelColor: Color = MosaicTone.sage.ink

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, ratio)))
                .stroke(accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(verbatim: "\(Int((min(1, max(0, ratio)) * 100).rounded()))%")
                .font(.system(size: size * 0.19, weight: .heavy, design: .monospaced))
                .foregroundStyle(labelColor)
        }
        .frame(width: size, height: size)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        SurfaceCard(padding: 28) {
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(CruftTheme.accentSoft)
                    Image(systemName: icon)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(CruftTheme.accentText)
                }
                .frame(width: 58, height: 58)

                Text(title)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(CruftTheme.ink)
                Text(message)
                    .font(.callout)
                    .foregroundStyle(CruftTheme.ink2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 440)

                if let actionTitle, let action {
                    Button(actionTitle, action: action)
                        .buttonStyle(AccentButtonStyle())
                        .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct AppIconView: View {
    let path: String
    var size: CGFloat = 42

    var body: some View {
        Image(nsImage: NSWorkspace.shared.icon(forFile: path))
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - Moulded Tactile Button Styles

struct AccentButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12.5, weight: .bold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(CruftTheme.accentOnSolid)
            .padding(.horizontal, 15)
            .padding(.vertical, 8.5)
            .background {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(CruftTheme.accentGradient)
                    .opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1) : 0.42)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(Color.white.opacity(0.24), lineWidth: 1)
                    .mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center))
            }
            .shadow(color: isEnabled ? CruftTheme.coral.opacity(0.28) : .clear, radius: 6, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct SafeActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12.5, weight: .bold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(Color.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8.5)
            .background {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(MosaicTone.sage.bar)
                    .opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1) : 0.40)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct CeramicButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var horizontalPadding: CGFloat = 13

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12.5, weight: .semibold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(isEnabled ? CruftTheme.ink : CruftTheme.ink3)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, 8)
            .background {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(configuration.isPressed ? CruftTheme.surface2 : CruftTheme.surface)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(CruftTheme.borderStrong, lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
