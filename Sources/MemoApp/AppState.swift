import SwiftUI

/// テーマの選択肢。
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return "システム"
        case .light: return "ライト"
        case .dark: return "ダーク"
        }
    }

    /// SwiftUI 用。`nil` はシステム追従。
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// AppKit 用（NSApp.appearance に反映）。
    var nsAppearance: NSAppearance? {
        switch self {
        case .system: return nil
        case .light: return NSAppearance(named: .aqua)
        case .dark: return NSAppearance(named: .darkAqua)
        }
    }
}

/// アプリ全体の設定状態。メモ本文は含めない（永続化しないため）。
/// フォントサイズ・テーマは UserDefaults に保存する。
final class AppState: ObservableObject {
    static let shared = AppState()

    static let minFontSize: CGFloat = 11
    static let maxFontSize: CGFloat = 48
    static let defaultFontSize: CGFloat = 16
    private static let fontStep: CGFloat = 2

    private enum Keys {
        static let fontSize = "fontSize"
        static let appearance = "appearance"
    }

    @Published var fontSize: CGFloat {
        didSet { UserDefaults.standard.set(Double(fontSize), forKey: Keys.fontSize) }
    }

    @Published var appearance: AppearanceMode {
        didSet {
            UserDefaults.standard.set(appearance.rawValue, forKey: Keys.appearance)
            applyAppearance()
        }
    }

    private init() {
        let storedSize = UserDefaults.standard.double(forKey: Keys.fontSize)
        self.fontSize = storedSize > 0 ? CGFloat(storedSize) : Self.defaultFontSize

        let storedAppearance = UserDefaults.standard.string(forKey: Keys.appearance)
        self.appearance = storedAppearance.flatMap(AppearanceMode.init(rawValue:)) ?? .system
    }

    func increaseFont() {
        fontSize = min(Self.maxFontSize, fontSize + Self.fontStep)
    }

    func decreaseFont() {
        fontSize = max(Self.minFontSize, fontSize - Self.fontStep)
    }

    func resetFont() {
        fontSize = Self.defaultFontSize
    }

    /// 現在のテーマ設定を NSApp に反映する。
    func applyAppearance() {
        NSApp.appearance = appearance.nsAppearance
    }
}
