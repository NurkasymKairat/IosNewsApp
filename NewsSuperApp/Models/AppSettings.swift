import Foundation

enum NewsLanguage: String, CaseIterable {
    case english = "en"
    case russian = "ru"
    case german = "de"
    case french = "fr"
    case spanish = "es"
    case italian = "it"
    case portuguese = "pt"
    case chinese = "zh"
    case japanese = "ja"
    case korean = "ko"
    case arabic = "ar"
    case hindi = "hi"
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .russian: return "Русский"
        case .german: return "Deutsch"
        case .french: return "Français"
        case .spanish: return "Español"
        case .italian: return "Italiano"
        case .portuguese: return "Português"
        case .chinese: return "中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .arabic: return "العربية"
        case .hindi: return "हिन्दी"
        }
    }
}

enum NewsRegion: String, CaseIterable {
    case us = "us"
    case ru = "ru"
    case gb = "gb"
    case de = "de"
    case fr = "fr"
    case es = "es"
    case it = "it"
    case br = "br"
    case cn = "cn"
    case jp = "jp"
    case kr = "kr"
    case ae = "ae"
    case `in` = "in"
    case au = "au"
    case ca = "ca"
    
    var displayName: String {
        switch self {
        case .us: return "United States"
        case .ru: return "Russia"
        case .gb: return "United Kingdom"
        case .de: return "Germany"
        case .fr: return "France"
        case .es: return "Spain"
        case .it: return "Italy"
        case .br: return "Brazil"
        case .cn: return "China"
        case .jp: return "Japan"
        case .kr: return "South Korea"
        case .ae: return "UAE"
        case .in: return "India"
        case .au: return "Australia"
        case .ca: return "Canada"
        }
    }
    
    var flagEmoji: String {
        switch self {
        case .us: return "🇺🇸"
        case .ru: return "🇷🇺"
        case .gb: return "🇬🇧"
        case .de: return "🇩🇪"
        case .fr: return "🇫🇷"
        case .es: return "🇪🇸"
        case .it: return "🇮🇹"
        case .br: return "🇧🇷"
        case .cn: return "🇨🇳"
        case .jp: return "🇯🇵"
        case .kr: return "🇰🇷"
        case .ae: return "🇦🇪"
        case .in: return "🇮🇳"
        case .au: return "🇦🇺"
        case .ca: return "🇨🇦"
        }
    }
}

class AppSettings {
    
    static let shared = AppSettings()
    
    private enum Keys {
        static let language = "news_language"
        static let region = "news_region"
        static let darkMode = "dark_mode"
        static let notificationsEnabled = "notifications_enabled"
    }
    
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    var language: NewsLanguage {
        get {
            if let rawValue = defaults.string(forKey: Keys.language),
               let language = NewsLanguage(rawValue: rawValue) {
                return language
            }
            return .english
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.language)
        }
    }
    
    var region: NewsRegion {
        get {
            if let rawValue = defaults.string(forKey: Keys.region),
               let region = NewsRegion(rawValue: rawValue) {
                return region
            }
            return .us
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.region)
        }
    }
    
    var isDarkModeEnabled: Bool {
        get {
            return defaults.bool(forKey: Keys.darkMode)
        }
        set {
            defaults.set(newValue, forKey: Keys.darkMode)
        }
    }
    
    var isNotificationsEnabled: Bool {
        get {
            return defaults.bool(forKey: Keys.notificationsEnabled)
        }
        set {
            defaults.set(newValue, forKey: Keys.notificationsEnabled)
        }
    }
    
    func resetToDefaults() {
        language = .english
        region = .us
        isDarkModeEnabled = false
        isNotificationsEnabled = true
    }
}
