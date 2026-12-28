//
//  StringConverter1.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/27/26.
//

import Foundation

/// Logic for converting a ``String`` from Generation 1.
enum StringConverter1 {
    static let terminatorCode: UInt8 = 0x50
    static let terminatorZero: UInt8 = 0x00
    
    static let tradeOTCode: UInt8 = 0x5d
    
    static let spaceCode: UInt8 = 0x7f
    
    static let terminator: Character = "\0"
    static let tradeOT: Character = "*"
    
    private static func isJapanese(_ char: Character) -> Bool {
        char >= "\u{3000}" && char <= "\u{30FC}"
    }
    
    /// Quick check if the input string is entirely Japanese characters.
    static func getIsJapanese(_ str: [Character]) -> Bool {
        for char in str {
            if !isJapanese(char) {
                return false
            }
        }
        
        return true
    }
    
    static func getIsEnglish(_ str: [Character]) -> Bool {
        !getIsJapanese(str) && !str.starts(with: [tradeOT])
    }
    
    private static func allCharsInTable(_ buffer: Data, table: [Character]) -> Bool {
        for char in buffer {
            let b = table[Int(char)]
            
            if b == terminator && char != terminatorCode && char != terminatorZero {
                return false
            }
        }
        
        return true
    }
    
    static func getIsJapanese(_ raw: Data) -> Bool {
        allCharsInTable(raw, table: tableJP)
    }
    
    static func getIsEnglish(_ raw: Data) -> Bool {
        allCharsInTable(raw, table: tableEN)
    }
    
    private static func isGermanicGlyph(_ b: UInt8) -> Bool {
        b - 0xc0 <= 6
    }
    
//    private static func isGermanicGlyph(_ char: Character) -> Bool {
//        let index = char.asciiValue! - Character("Ä").asciiValue!
//        let shift: Int = 0x8000208080002080 &<< index
//        let mask = index &- 64
//
//        return UInt8(shift) & mask < 0
//    }
//    
//    static func isGens12German(_ buffer: Data) -> Bool {
//        for b in buffer {
//            if isGermanicGlyph(b) {
//                return true
//            }
//        }
//        
//        return false
//    }
    
//    static func isGens12German(_ str: [Character]) -> Bool {
//        for char in str {
//            if isGermanicGlyph(char) {
//                return true
//            }
//        }
//        
//        return false
//    }
    
    /// Converts Generation 1 encoded data in a string.
    static func loadString(_ buffer: Data, isJapanese: Bool) -> ([Character], Int) {
        // TODO: check if isHangul for StringConverter2KOR
        
        if buffer.count == 0 {
            return ([], 0)
        }
        
        if buffer[0] == tradeOTCode {
            // in-game trade
            return ([tradeOT], 1)
        }
        
        var count = 0
        var result: [Character] = []
        let table = isJapanese ? tableJP : tableEN
        for index in 0 ..< buffer.count {
            let value = Int(buffer[index])
            let char = table[value]
            
            if char == terminator {
                break
            }
            
            result.append(char)
            count += 1
        }
        
        return (result, count)
    }
    
    /// Converts Generation 1 encoded data into a string.
    static func getString(_ buffer: Data, isJapanese: Bool) -> String {
        // TODO: check if isHangul for SringConverter2KOR
        
        let (chars, count) = loadString(buffer, isJapanese: isJapanese)
        
        return String(chars.prefix(count))
    }
    
    static let hiragana: String = "\u{3079}\u{307A}\u{3078}\u{308A}"
    
    /// Tries to remap the user input to a valid character.
    private static func tryGetUserFriendlyRemap(_ table: [Character], char: Character) -> (Int, Bool) {
        if hiragana.contains(char) {
            let adjustedScalar = char.unicodeScalars.first!.value + 0x60
            let adjustedChar = Character(UnicodeScalar(adjustedScalar)!)
            let index = table.firstIndex(of: adjustedChar) ?? -1
            
            return (index, true)
        }
        
        return (0, false)
    }
    
    private static func tryGetIndex(_ table: [Character], char: Character) -> (Int, Bool) {
        let index = table.firstIndex(of: char) ?? -1
        if index == -1 {
            return tryGetUserFriendlyRemap(table, char: char)
        }
        
        return (index, index != 0)
    }
    
    /// Converts a string to Generation 1 encoded data
    static func setString(destination: inout Data, value: [Character], maxLength: Int, isJapanese: Bool, option: StringConverterOption = .clear50) -> Int {
        // TODO: isHangul, StringConverter2KOR
        
        if option == .clearZero {
            destination.replaceSubrange(0 ..< destination.count, with: Data(count: destination.count))
        } else if option == .clear50 {
            destination.replaceSubrange(0 ..< destination.count, with: Data(repeating: terminatorCode, count: destination.count))
        } else if option == .clear7F {
            destination.replaceSubrange(0 ..< destination.count, with: Data(repeating: spaceCode, count: destination.count))
        }
        
        if value.count == 0 {
            return 0
        }
        
        if value[0] == tradeOT {
            destination[0] = tradeOTCode
            destination[1] = terminatorCode
            return 2
        }
        
        var cappedValue = value
        if value.count > maxLength {
            cappedValue = Array(value.prefix(maxLength))
        }
        
        let table = isJapanese ? tableJP : tableEN
        
        var count = 0
        for index in 0 ..< cappedValue.count {
            let (foundIndex, wasSuccessful) = tryGetIndex(table, char: cappedValue[index])
            
            if !wasSuccessful {
                break
            }
            destination[index] = UInt8(foundIndex)
            count += 1
        }
        
        if count == destination.count {
            return count
        }
        
        destination[count] = terminatorCode
        return count + 1
    }
    
    // MARK: Character Tables

    static let NUL = terminator
    static let TOT = tradeOT
    static let LPK: Character = "{"
    static let LMN: Character = "}"
    static let MNY: Character = "¥"
    static let LPO: Character = "@"
    static let LKE: Character = "#"
    static let LEA: Character = "%"
    static let DOT: Character = "\u{2024}"
    static let SPF: Character = "\u{3000}"
    static let SPH: Character = " "
    
    static let tableEN: [Character] = [
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 00-0F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 10-1F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 20-2F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 30-3F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 40-4F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, TOT, NUL, NUL, // 50-5F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 60-6F
        LPO, LKE, "“", "”", NUL, "…", NUL, NUL, NUL, "┌", "─", "┐", "│", "└", "┘", SPH, // 70-7F
        "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", // 80-8F
        "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "(", ")", ":", ";", "[", "]", // 90-9F
        "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", // A0-AF
        "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "à", "è", "é", "ù", "À", "Á", // B0-BF
        "Ä", "Ö", "Ü", "ä", "ö", "ü", "È", "É", "Ì", "Í", "Ñ", "Ò", "Ó", "Ù", "Ú", "á", // C0-CF
        "ì", "í", "ñ", "ò", "ó", "ú", "º", NUL, NUL, NUL, NUL, NUL, NUL, NUL, "←", "\"", // D0-DF
        "’", LPK, LMN, "-", NUL, NUL, "?", "!", DOT, "&", LEA, "→", "▷", "▶", "▼", "♂", // E0-EF
        MNY, "×", ".", "/", ",", "♀", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", // F0-FF
    ]
    
    static let tableJP: [Character] = [
        NUL, NUL, NUL, NUL, NUL, "ガ", "ギ", "グ", "ゲ", "ゴ", "ザ", "ジ", "ズ", "ゼ", "ゾ", "ダ", // 00-0F
        "ヂ", "ヅ", "デ", "ド", NUL, NUL, NUL, NUL, NUL, "バ", "ビ", "ブ", "ボ", NUL, NUL, NUL, // 10-1F
        NUL, NUL, NUL, NUL, NUL, NUL, "が", "ぎ", "ぐ", "げ", "ご", "ざ", "じ", "ず", "ぜ", "ぞ", // 20-2F
        "だ", "ぢ", "づ", "で", "ど", NUL, NUL, NUL, NUL, NUL, "ば", "び", "ぶ", "ベ", "ぼ", NUL, // 30-3F
        "パ", "ピ", "プ", "ポ", "ぱ", "ぴ", "ぷ", "ペ", "ぽ", NUL, NUL, NUL, NUL, NUL, NUL, NUL, // 40-4F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, TOT, NUL, NUL, // 50-5F
        NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, NUL, "ぃ", "ぅ", // 60-6F
        "「", "」", "『", "』", "・", "⋯", "ぁ", "ぇ", "ぉ", NUL, NUL, NUL, NUL, NUL, NUL, SPF, // 70-7F
        "ア", "イ", "ウ", "エ", "オ", "カ", "キ", "ク", "ケ", "コ", "サ", "シ", "ス", "セ", "ソ", "タ", // 80-8F
        "チ", "ツ", "テ", "ト", "ナ", "ニ", "ヌ", "ネ", "ノ", "ハ", "ヒ", "フ", "ホ", "マ", "ミ", "ム", // 90-9F
        "メ", "モ", "ヤ", "ユ", "ヨ", "ラ", "ル", "レ", "ロ", "ワ", "ヲ", "ン", "ッ", "ャ", "ュ", "ョ", // A0-AF
        "ィ", "あ", "い", "う", "え", "お", "か", "き", "く", "け", "こ", "さ", "し", "す", "せ", "そ", // B0-BF
        "た", "ち", "つ", "て", "と", "な", "に", "ぬ", "ね", "の", "は", "ひ", "ふ", "ヘ", "ほ", "ま", // C0-CF
        "み", "む", "め", "も", "や", "ゆ", "よ", "ら", "リ", "る", "れ", "ろ", "わ", "を", "ん", "っ", // D0-DF
        "ゃ", "ゅ", "ょ", "ー", "\u{309A}", "\u{3099}", "？", "！", "。", "ァ", "ゥ", "ェ", NUL, NUL, NUL, "♂", // E0-EF
        MNY, "×", "．", "／", "ォ", "♀", "０", "１", "２", "３", "４", "５", "６", "７", "８", "９", // F0-FF
    ]
}
