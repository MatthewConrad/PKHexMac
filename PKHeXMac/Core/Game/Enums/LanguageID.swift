//
//  LanguageID.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/6/24.
//

import Foundation

enum LanguageID: Int, CaseIterable, Comparable {
    case
        /// Undefined Language ID, usually indicative of a value not being set. Gen5 Japanese In-game Trades happen to not have their Language value set, and express Language=0.
        hacked = 0,

        /// Japanese (日本語)
        japanese = 1,

        /// English (US/UK/AU)
        english = 2,

        /// French (Français)
        french = 3,

        /// Italian (Italiano)
        italian = 4,

        /// German (Deutsch)
        german = 5,

        /// Unused Language ID. Was reserved for Korean in Gen3 but never utilized.
        UNUSED_6 = 6,

        /// Spanish (Español)
        spanish = 7,

        /// Korean (한국어)
        korean = 8,

        /// Chinese Simplified (简体中文)
        chineseS = 9,

        /// Chinese Traditional (繁體中文)
        chineseT = 10,

        /// Spanish (LATAM)
        spanishL = 11

    static func < (lhs: LanguageID, rhs: LanguageID) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    /// Converts `LanguageID`  to `LanguageGC`.
    func toLanguageGC() -> LanguageGC {
        switch self {
        case .hacked:
            return LanguageGC.hacked
        case .japanese:
            return LanguageGC.japanese
        case .english:
            return LanguageGC.english
        case .german:
            return LanguageGC.german
        case .french:
            return LanguageGC.french
        case .spanish:
            return LanguageGC.spanish
        case .italian:
            return LanguageGC.italian
        default:
            return LanguageGC.english
        }
    }
}

enum LanguageGC: Int, CaseIterable, Comparable {
    case
        /// Undefined Language ID, usually indicative of a value not being set.
        /// Gen5 Japanese In-game Trades happen to not have their Language value set, and express Language=0.
        hacked = 0,

        /// Japanese (日本語)
        japanese = 1,

        /// English (US/UK/AU)
        english = 2,

        /// German (Deutsch)
        german = 3,

        /// French (Français)
        french = 4,

        /// Italian (Italiano)
        italian = 5,

        /// Spanish (Español)
        spanish = 6,

        /// Unused Language ID. Was reserved for Korean in Gen3 but never utilized.
        UNUSED_6 = 7

    static func < (lhs: LanguageGC, rhs: LanguageGC) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    /// Converts `LanguageGC`  to `LanguageID`.
    func toLanguageID() -> LanguageID {
        switch self {
        case .hacked:
            return LanguageID.hacked
        case .japanese:
            return LanguageID.japanese
        case .english:
            return LanguageID.english
        case .german:
            return LanguageID.german
        case .french:
            return LanguageID.french
        case .spanish:
            return LanguageID.spanish
        case .italian:
            return LanguageID.italian
        default:
            return LanguageID.english
        }
    }
}
