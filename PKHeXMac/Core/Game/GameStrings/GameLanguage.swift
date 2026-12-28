//
//  GameLanguage.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/7/24.
//

import Foundation

enum GameLanguage {
    /// Language codes supported for loading string resources
    static let languageCodes: [String] = ["ja", "en", "fr", "it", "de", "es", "ko", "zh", "zh2"]

    /// Pokétransporter location names, ordered per index of `LanguageCodes`
    static let ptransp: [String] = ["ポケシフター", "Poké Transfer", "Poké Fret", "Pokétrasporto", "Poképorter", "Pokétransfer", "포케시프터", "宝可传送", "寶可傳送"]

    static let defaultLanguage = "en"
    static let defaultLanguageIndex = 1

    static var languageCount: Int {
        return languageCodes.count
    }

    static func language2Char(lang: Int) -> String {
        lang >= languageCount ? defaultLanguage : languageCodes[lang]
    }

    /// Gets the index of a given language.
    /// - parameters:
    ///   - lang: a valid LanguageCode
    /// - returns: the index of the language code, or `DefaultLanguageIndex` as a fallback
    static func getLanguageIndex(lang: String) -> Int {
        return languageCodes.firstIndex(of: lang) ?? defaultLanguageIndex
    }

    static func getLanguage(lang: String) -> LanguageID {
        switch lang {
        case "ja":
            .japanese
        case "en":
            .english
        case "fr":
            .french
        case "it":
            .italian
        case "de":
            .german
        case "es":
            .spanish
        case "es-419":
            .spanishL
        case "ko":
            .korean
        case "zh-Hans":
            .chineseS
        case "zh-Hant":
            .chineseT
        default:
            .english
        }
    }

    /// Gets the Met Location display name for the PokeTransporter
    /// - parameters:
    ///   - index: an index of LanguageCodes
    /// - returns: a PokeTransporter location name
    static func getTransporterName(index: Int) -> String {
        return if index < 0 || index >= ptransp.count {
            ptransp[2]
        } else {
            ptransp[index]
        }
    }

    /// Gets the Met Location display name for the PokeTransporter
    /// - parameters:
    ///   - lang: a LanguageCode
    /// - returns: a PokeTransporter location name
    static func getTransporterName(lang: String) -> String {
        return getTransporterName(index: getLanguageIndex(lang: lang))
    }

    /// Gets a list of strings for the specified language and file type
    static func getStrings(id: String, lang: String, type: String = "text", path: String = "") -> [String] {
        let data = ResourceUtil.getStringList(fileName: id, langCode: lang, type: type, path: path)

        return data.count > 0 ? data : ResourceUtil.getStringList(fileName: id, langCode: defaultLanguage, type: type, path: path)
    }
}
