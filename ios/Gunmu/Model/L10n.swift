import Foundation

/// 极简本地化：调用处直接写“中文 / English”，运行时按设置取一个。
/// 语言选项存在 UserDefaults("gunmu.lang")，App 根视图监听它并整体重建。
enum L {
    static var langCode: String {
        UserDefaults.standard.string(forKey: "gunmu.lang") ?? "system"
    }

    static var isEN: Bool {
        switch langCode {
        case "en": return true
        case "zh": return false
        default:
            let p = Locale.preferredLanguages.first ?? "en"
            return !p.hasPrefix("zh")
        }
    }

    static func t(_ zh: String, _ en: String) -> String {
        isEN ? en : zh
    }
}

/// 外观模式。
enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return L.t("跟随系统", "System")
        case .light: return L.t("浅色", "Light")
        case .dark: return L.t("深色", "Dark")
        }
    }
}

/// 语言选项。
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, zh, en

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return L.t("跟随系统", "System")
        case .zh: return "简体中文"
        case .en: return "English"
        }
    }
}