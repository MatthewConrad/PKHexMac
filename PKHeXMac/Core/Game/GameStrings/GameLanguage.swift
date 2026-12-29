//
//  GameLanguage.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/7/24.
//

import Foundation

enum GameLanguage {
    /// Language codes supported for loading string resources
    static let languageCodes: [String] = ["ja", "en", "fr", "it", "de", "es", "es-419", "ko", "zh-Hans", "zh-Hant"]

    static let defaultLanguage = "en"
    static let defaultLanguageIndex = 1

    static var languageCount: Int {
        return languageCodes.count
    }

    /// Language codes supports for loading string resources.
    static var allSupportedLanguages: [String] {
        languageCodes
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

    static func getLanguageCode(index: Int) -> String {
        index >= languageCount ? defaultLanguage : languageCodes[index]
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

    /// Checks whether the language code is supported.
    static func isLanguageValid(_ lang: String) -> Bool {
        languageCodes.contains(lang)
    }

    /// Gets a list of strings for the specified language and file type
    static func getStrings(id: String, lang: String, type: String = "text") -> [String] {
        let data = ResourceUtil.getStringList(fileName: id, langCode: lang, type: type)

        return data.count > 0 ? data : ResourceUtil.getStringList(fileName: id, langCode: defaultLanguage, type: type)
    }
}

// TODO: LanguageStorage?
