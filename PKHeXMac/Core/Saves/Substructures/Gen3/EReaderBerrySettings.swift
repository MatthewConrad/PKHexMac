//
//  EReaderBerrySettings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/29/26.
//

import Foundation

enum EReaderBerrySettings {
    /// e-Reader Berry is Enigma or a special berry (from e-Reader data)
    static var isEnigma: Bool = true

    /// e-Reader Berry Name
    static var name: String = ""

    static var language: LanguageID = .hacked

    static var status: EReaderBerryMatch {
        if isEnigma {
            return .noData
        }

        if EReaderBerrySettings.isUSAName(name) {
            return switch language {
            case .hacked:
                .validAny
            case let x where x != .japanese:
                .validUSA
            default:
                .invalidUSA
            }
        }

        if EReaderBerrySettings.isJPNName(name) {
            return switch language {
            case .hacked:
                .validAny
            case .japanese:
                .validJPN
            default:
                .invalidUSA
            }
        }

        return .noMatch
    }

    static func isUSAName(_ name: String) -> Bool {
        ["PUMKIN", "DRASH", "EGGANT", "STRIB", "CHILAN", "NUTPEA"].contains(name)
    }

    static func isJPNName(_ name: String) -> Bool {
        [
            "カチャ", "ブ－カ", "ビスナ", "エドマ", "ホズ", "ラッカ",
            // JP Series 2
            "ギネマ", "クオ", "ヤゴ", "トウガ", "ニニク",
            "トポ" // TOPO
        ].contains(name)
    }

    // TODO: uncomment after Sav3
//    static func loadFrom(_ save: Sav3) {
//        language = save.isJapanese ? LanguageID.japanese : LanguageID.english
//
//        if save.isEBerryEnigma {
//            isEnigma = true
//            name = ""
//        } else {
//            isEnigma = false
//            name = save.eBerryName
//        }
//    }
}

/// For use in validating the current e-Reader Berry settings.
enum EReaderBerryMatch: Int {
    case noMatch,
         /// Invalid, no data provided from save file.
         noData,
         /// Invalid, USA berry name on JPN save.
         invalidUSA,
         /// Invalid, JPN berry name on USA save.
         invalidJPN,
         /// Valid, berry name matches either USA/JPN on save with ambiguous language
         validAny,
         /// Valid, berry name matches a USA berry name
         validUSA,
         /// Valid, berry name matches a JPN berry name
         validJPN
}
