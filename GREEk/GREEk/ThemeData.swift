import UIKit

struct ThemeData {
    let id: String
    let name: String
    let light: Bool
    let bgHex: String
    let bg2Hex: String
    let panelHex: String
    let panel2Hex: String
    let textHex: String
    let mutedHex: String
    let accentHex: String
    let accent2Hex: String
    let onAccentHex: String
    let borderHex: String

    var bg: UIColor { ThemeData.color(bgHex) }
    var bg2: UIColor { ThemeData.color(bg2Hex) }
    var panel: UIColor { ThemeData.color(panelHex) }
    var panel2: UIColor { ThemeData.color(panel2Hex) }
    var text: UIColor { ThemeData.color(textHex) }
    var muted: UIColor { ThemeData.color(mutedHex) }
    var accent: UIColor { ThemeData.color(accentHex) }
    var accent2: UIColor { ThemeData.color(accent2Hex) }
    var onAccent: UIColor { ThemeData.color(onAccentHex) }
    var border: UIColor { ThemeData.color(borderHex) }

    static func color(_ hex: String) -> UIColor {
        var h = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var alpha: CGFloat = 1.0
        if h.count == 8 {
            let a = h.prefix(2)
            h = String(h.dropFirst(2))
            alpha = CGFloat(Int(a, radix: 16) ?? 255) / 255.0
        }
        guard let v = UInt32(h, radix: 16) else { return .clear }
        return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255.0,
                       green: CGFloat((v >> 8) & 0xFF) / 255.0,
                       blue: CGFloat(v & 0xFF) / 255.0,
                       alpha: alpha)
    }

    static let themes: [ThemeData] = [
        ThemeData(id: "greek-neon", name: "GREEk Neon", light: false, bgHex: "#050806", bg2Hex: "#0a1710", panelHex: "#0c1611", panel2Hex: "#13241c", textHex: "#e9fff2", mutedHex: "#7fa991", accentHex: "#00ff85", accent2Hex: "#00d9ff", onAccentHex: "#02160b", borderHex: "#2900FF85"),
        ThemeData(id: "liquid-glass", name: "Liquid Glass", light: false, bgHex: "#081426", bg2Hex: "#0f2438", panelHex: "#16304e", panel2Hex: "#22446c", textHex: "#f2fbff", mutedHex: "#a9c6dc", accentHex: "#7de3ff", accent2Hex: "#c4b5fd", onAccentHex: "#04121f", borderHex: "#66FFFFFF"),
        ThemeData(id: "gx-red", name: "GX Red", light: false, bgHex: "#080405", bg2Hex: "#17090b", panelHex: "#150a0c", panel2Hex: "#241114", textHex: "#fff0f0", mutedHex: "#a9888c", accentHex: "#ff2e43", accent2Hex: "#ff8a00", onAccentHex: "#120404", borderHex: "#33FF2E43"),
        ThemeData(id: "gx-cyan", name: "GX Cyan", light: false, bgHex: "#03080a", bg2Hex: "#071820", panelHex: "#09161c", panel2Hex: "#0f2530", textHex: "#e8fbff", mutedHex: "#7fa4b2", accentHex: "#00e5ff", accent2Hex: "#7c5cff", onAccentHex: "#03161c", borderHex: "#3300E5FF"),
        ThemeData(id: "amoled", name: "AMOLED Pro", light: false, bgHex: "#000000", bg2Hex: "#050505", panelHex: "#050505", panel2Hex: "#0e0e0e", textHex: "#f5f5f5", mutedHex: "#8c8c8c", accentHex: "#00ff85", accent2Hex: "#d9ffe9", onAccentHex: "#03150c", borderHex: "#1FFFFFFF"),
        ThemeData(id: "cyberpunk", name: "Cyberpunk", light: false, bgHex: "#0c0414", bg2Hex: "#1a0a2b", panelHex: "#150a24", panel2Hex: "#24123a", textHex: "#fff7e0", mutedHex: "#b7a0c9", accentHex: "#fcee0a", accent2Hex: "#ff2a6d", onAccentHex: "#151200", borderHex: "#33FCEE0A"),
        ThemeData(id: "matrix", name: "Matrix", light: false, bgHex: "#020a04", bg2Hex: "#06170b", panelHex: "#061309", panel2Hex: "#0b2412", textHex: "#d9ffe0", mutedHex: "#6fae7f", accentHex: "#39ff14", accent2Hex: "#00c853", onAccentHex: "#02180a", borderHex: "#2E39FF14"),
        ThemeData(id: "synthwave", name: "Synthwave", light: false, bgHex: "#100418", bg2Hex: "#220b3a", panelHex: "#1a082c", panel2Hex: "#2b1049", textHex: "#ffeaff", mutedHex: "#b591d4", accentHex: "#ff4dd8", accent2Hex: "#7a5cff", onAccentHex: "#1c0518", borderHex: "#38FF4DD8"),
        ThemeData(id: "sunset", name: "Sunset Drive", light: false, bgHex: "#120706", bg2Hex: "#2a120c", panelHex: "#1e0d0b", panel2Hex: "#331714", textHex: "#fff1e6", mutedHex: "#c59a8e", accentHex: "#ff8a3d", accent2Hex: "#ff3d81", onAccentHex: "#1a0b03", borderHex: "#38FF8A3D"),
        ThemeData(id: "ocean", name: "Deep Ocean", light: false, bgHex: "#02101a", bg2Hex: "#062434", panelHex: "#08202f", panel2Hex: "#0d3347", textHex: "#e4f8ff", mutedHex: "#7fa9be", accentHex: "#22d3ee", accent2Hex: "#3b82f6", onAccentHex: "#03161e", borderHex: "#3322D3EE"),
        ThemeData(id: "aurora", name: "Aurora", light: false, bgHex: "#060a16", bg2Hex: "#0f1a33", panelHex: "#0c1426", panel2Hex: "#15223f", textHex: "#eef2ff", mutedHex: "#8e9bc4", accentHex: "#6ee7b7", accent2Hex: "#a78bfa", onAccentHex: "#04201a", borderHex: "#2E6EE7B7"),
        ThemeData(id: "nord", name: "Nord", light: false, bgHex: "#1a212b", bg2Hex: "#222d3a", panelHex: "#232d3a", panel2Hex: "#2e3b4b", textHex: "#eceff4", mutedHex: "#a3b1c6", accentHex: "#88c0d0", accent2Hex: "#b48ead", onAccentHex: "#0d1a22", borderHex: "#3388C0D0"),
        ThemeData(id: "sakura", name: "Sakura", light: false, bgHex: "#150b12", bg2Hex: "#2b1724", panelHex: "#22121d", panel2Hex: "#321d2b", textHex: "#fff0f7", mutedHex: "#caa0b6", accentHex: "#ff7eb6", accent2Hex: "#ffd166", onAccentHex: "#2a0a1a", borderHex: "#38FF7EB6"),
        ThemeData(id: "gold", name: "Royal Gold", light: false, bgHex: "#090704", bg2Hex: "#1a1306", panelHex: "#141008", panel2Hex: "#221b0e", textHex: "#fff6dd", mutedHex: "#b8a67c", accentHex: "#ffc83d", accent2Hex: "#ff9d00", onAccentHex: "#1a1203", borderHex: "#38FFC83D"),
        ThemeData(id: "ember", name: "Ember", light: false, bgHex: "#0f0403", bg2Hex: "#270b07", panelHex: "#1b0806", panel2Hex: "#2c100c", textHex: "#ffeeea", mutedHex: "#c1887f", accentHex: "#ff5a36", accent2Hex: "#ffb03a", onAccentHex: "#1a0703", borderHex: "#38FF5A36"),
        ThemeData(id: "ice", name: "Arctic Ice", light: false, bgHex: "#06111a", bg2Hex: "#0c2638", panelHex: "#0b1d2b", panel2Hex: "#123247", textHex: "#eaf7ff", mutedHex: "#86afc9", accentHex: "#7dd3fc", accent2Hex: "#e0f2fe", onAccentHex: "#052030", borderHex: "#387DD3FC"),
        ThemeData(id: "forest", name: "Forest", light: false, bgHex: "#05100a", bg2Hex: "#0e2617", panelHex: "#0b1b11", panel2Hex: "#122f1d", textHex: "#edfff3", mutedHex: "#82ad93", accentHex: "#4ade80", accent2Hex: "#facc15", onAccentHex: "#052012", borderHex: "#334ADE80"),
        ThemeData(id: "lavender", name: "Lavender", light: false, bgHex: "#110e1e", bg2Hex: "#221c3d", panelHex: "#1a1630", panel2Hex: "#282146", textHex: "#f4f0ff", mutedHex: "#a097c9", accentHex: "#b794f4", accent2Hex: "#f687b3", onAccentHex: "#120a24", borderHex: "#38B794F4"),
        ThemeData(id: "mono", name: "Monochrome", light: false, bgHex: "#0a0a0a", bg2Hex: "#151515", panelHex: "#131313", panel2Hex: "#1f1f1f", textHex: "#f5f5f5", mutedHex: "#999999", accentHex: "#ffffff", accent2Hex: "#bdbdbd", onAccentHex: "#0a0a0a", borderHex: "#24FFFFFF"),
        ThemeData(id: "frost-light", name: "Frost Light", light: true, bgHex: "#e8eef6", bg2Hex: "#dbe6f3", panelHex: "#ffffff", panel2Hex: "#edf2f9", textHex: "#0f172a", mutedHex: "#58677c", accentHex: "#0284c7", accent2Hex: "#6366f1", onAccentHex: "#ffffff", borderHex: "#1F0F172A"),
        ThemeData(id: "paper-light", name: "Paper Light", light: true, bgHex: "#f3ecdf", bg2Hex: "#e9dfcd", panelHex: "#fffaf1", panel2Hex: "#f1e7d6", textHex: "#2a2118", mutedHex: "#7b6b58", accentHex: "#c2410c", accent2Hex: "#0f766e", onAccentHex: "#ffffff", borderHex: "#242A2118"),
        ThemeData(id: "ny-night", name: "Новогодняя ночь", light: false, bgHex: "#050a1c", bg2Hex: "#0c1a3e", panelHex: "#09122b", panel2Hex: "#13214a", textHex: "#f4f7ff", mutedHex: "#8ea4cc", accentHex: "#ffd166", accent2Hex: "#ff4d6d", onAccentHex: "#1a1203", borderHex: "#38FFD166"),
        ThemeData(id: "ny-spruce", name: "Ёлка в огнях", light: false, bgHex: "#03130d", bg2Hex: "#082a1b", panelHex: "#061c13", panel2Hex: "#0d3322", textHex: "#effff6", mutedHex: "#7fb89d", accentHex: "#ffd166", accent2Hex: "#ff5d5d", onAccentHex: "#1a1203", borderHex: "#38FFD166"),
        ThemeData(id: "ny-frost", name: "Морозный иней", light: false, bgHex: "#04101f", bg2Hex: "#0b2340", panelHex: "#08182e", panel2Hex: "#0f2a4a", textHex: "#eef7ff", mutedHex: "#86a6c9", accentHex: "#8be9fd", accent2Hex: "#c4b5fd", onAccentHex: "#04121f", borderHex: "#3D8BE9FD"),
        ThemeData(id: "ny-tangerine", name: "Мандарины и снег", light: false, bgHex: "#0a0b1e", bg2Hex: "#1c1a3a", panelHex: "#12122b", panel2Hex: "#1e1c42", textHex: "#fff6ec", mutedHex: "#b0a3c6", accentHex: "#ff8a3d", accent2Hex: "#ffd166", onAccentHex: "#1d0e02", borderHex: "#3DFF8A3D"),
        ThemeData(id: "ny-morning", name: "Снежное утро", light: true, bgHex: "#eaf1fa", bg2Hex: "#d8e5f5", panelHex: "#ffffff", panel2Hex: "#eef4fb", textHex: "#0d1b33", mutedHex: "#5a6b85", accentHex: "#d62839", accent2Hex: "#0f9d76", onAccentHex: "#ffffff", borderHex: "#1F0D1B33")
    ]

    static func byId(_ id: String?) -> ThemeData {
        if let id = id, let t = themes.first(where: { $0.id == id }) { return t }
        return themes[0]
    }
}

struct SearchEngineInfo {
    let id: String
    let name: String
    let colorHex: String
    let urlTemplate: String

    static let all: [SearchEngineInfo] = [
        SearchEngineInfo(id: "duckduckgo", name: "DuckDuckGo", colorHex: "#de5833", urlTemplate: "https://duckduckgo.com/?q="),
        SearchEngineInfo(id: "yandex", name: "Яндекс", colorHex: "#fc3f1d", urlTemplate: "https://yandex.ru/search/?text="),
        SearchEngineInfo(id: "google", name: "Google", colorHex: "#4285f4", urlTemplate: "https://www.google.com/search?q=")
    ]

    static func byId(_ id: String?) -> SearchEngineInfo {
        if let id = id, let e = all.first(where: { $0.id == id }) { return e }
        return all[1]
    }
}
