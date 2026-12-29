//
//  HiddenPower.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/29/26.
//

import Foundation

/// Logic for calculating a Hidden Power Type based on IVs and generation-format.
enum HiddenPower {
    /// Count of unique Hidden Power types.
    static var typeCount: Int {
        16
    }
    
    private static var noResult = Int(UInt8.max)
    
    /// Hidden Power IV values (even or odd) to achieve a specified type.
    /// - remark: There are other IV combinations to achieve each type; these are precomputed for fast modification.
    static var defaultLowBits: [Int] {
        [
            0b000011, // Fighting
            0b001000, // Flying
            0b001011, // Poison
            0b001111, // Ground
            0b010011, // Rock
            0b011001, // Bug
            0b011101, // Ghost
            0b011111, // Steel
            0b100101, // Fire
            0b101001, // Water
            0b101101, // Grass
            0b101111, // Electric
            0b110101, // Psychic
            0b111001, // Ice
            0b111101, // Dragon
            0b111111, // Dark
        ]
    }
    
    private static var sixBitType: [Int] {
        [
            // (low-bit mash) * 15 / 63
            00, 00, 00, 00, 00, 01, 01, 01,
            01, 02, 02, 02, 02, 03, 03, 03,
            03, 04, 04, 04, 04, 05, 05, 05,
            05, 05, 06, 06, 06, 06, 07, 07,
            07, 07, 08, 08, 08, 08, 09, 09,
            09, 09, 10, 10, 10, 10, 10, 11,
            11, 11, 11, 12, 12, 12, 12, 13,
            13, 13, 13, 14, 14, 14, 14, 15,
        ]
    }
    
    /// Gets the current Hidden Power type of the input `ivs` for the requested format.
    static func getType(_ ivs: [Int], context: EntityContext) -> Int {
        context.isEraGameBoy ? getTypeGB(ivs) : getType(ivs)
    }
    
    /// Gets the current Hidden Power type of the input `ivs` for Gens 3+.
    static func getType(_ ivs: [Int]) -> Int {
        var hp = 0
        for index in 0 ..< 6 {
            hp |= (ivs[index] & 1) << index
        }
        
        return sixBitType[hp]
    }
    
    /// Gets the current Hidden Power type of the IV `value` for Gens 3+.
    static func getType(_ value: Int) -> Int {
        var remaining = value
        var hp = 0
        for index in 0 ..< 6 {
            hp |= (remaining & 1) << index
            remaining >>= 5
        }
        
        return sixBitType[hp]
    }
    
    /// Gets the current Hidden Power type of the input `ivs` for Gens 1/2.
    static func getTypeGB(_ ivs: [Int]) -> Int {
        let atk = ivs[1], def = ivs[2]
        
        return ((atk & 3) << 2) | (def & 3)
    }
    
    static func getTypeGB(_ value: Int) -> Int {
        ((value >> 10) & 0b1100) | ((value >> 8) & 0b11)
    }
    
    /// Checks if the `value` is not one of the valid HP types.
    static func isInvalidType(_ value: Int) -> Bool {
        value >= typeCount
    }
    
    /// Gets the type name index of the `value` Hidden Power type.
    static func getTypeIndex(_ value: Int) -> Int? {
        if isInvalidType(value) {
            return nil
        }
        
        return value + 1 // offset to account for normal being invalid
    }
    
    /// Modifies the provided `ivs` to have the requested Hidden Power `type` for Gens 1/2.
    /// - returns: `true` if the HP of the `ivs` is attained, with or without modifications.
    static func setTypeGB(ivs: inout [Int], type: Int) -> Bool {
        ivs[1] = (ivs[1] & 0b1100) | (type >> 2)
        ivs[2] = (ivs[2] & 0b1100) | (type & 3)
        
        return true
    }
    
    /// Modifies the provided `ivs` to have the requested Hidden Power `type` for Gens 3+.
    /// - returns: `true` if the HP of the `ivs` is attained, with or without modifications.
    static func setIVsForType(ivs: inout [Int], type: Int) -> Bool {
        if getType(ivs) == type {
            return true
        }
        
        let flawlessCount = ivs.count { $0 == 31 }
        if flawlessCount == 0 {
            return false
        }
        
        if flawlessCount == ivs.count {
            setIVs(ivs: &ivs, type: type)
            return true
        }
        
        let bits = getSuggestedIVs(ivs: ivs, type: type)
        if bits == noResult {
            return false
        }
        
        forceLowBits(ivs: &ivs, bits: bits)
        return true
    }
    
    /// Modifies the provided `ivs` to have the requested Hidden Power `type`.
    /// - returns: `true` if the HP of the `ivs` is attained, with or without modifications.
    static func setIVsForType(ivs: inout [Int], type: Int, context: EntityContext) -> Bool {
        context.isEraGameBoy ? setTypeGB(ivs: &ivs, type: type) : setIVsForType(ivs: &ivs, type: type)
    }
    
    static func setIVs(ivs: inout [Int], type: Int, context: EntityContext = Latest.context) {
        if context.isEraGameBoy {
            _ = setTypeGB(ivs: &ivs, type: type)
        } else {
            forceLowBits(ivs: &ivs, bits: defaultLowBits[type])
        }
    }
    
    static func setIVs(ivs: Int, type: Int) -> Int {
        let bits = defaultLowBits[type]
        
        var modifiedIVs = ivs
        for index in 0 ..< 6 {
            let bit = (bits >> index) & 1
            let bitIndex = index * 5
            let mask = 1 << bitIndex
            
            if bit == 0 {
                modifiedIVs &= ~mask
            } else {
                modifiedIVs |= mask
            }
        }
        
        return modifiedIVs
    }
    
    private static func getSuggestedIVs(ivs: [Int], type: Int) -> Int {
        guard var index = sixBitType.firstIndex(of: type) else {
            return noResult
        }
        
        var bestIndex = noResult
        var bestIndexFlaws = 6
        
        repeat {
            var flaws = getFlawedBitCount(ivs: ivs, bitValue: index)
            if flaws >= bestIndexFlaws {
                continue
            }
            
            bestIndex = index
            bestIndexFlaws = flaws
            index += 1
        } while index < sixBitType.count && sixBitType[index] == type
        
        return bestIndex
    }
    
    private static func getFlawedBitCount(ivs: [Int], bitValue: Int) -> Int {
        let max = 31
        
        var flaws = 0
        for index in 0 ..< ivs.count {
            let iv = ivs[index]
            
            if (iv & 1) == (bitValue & (1 << index)) {
                continue
            }
            
            if iv != max {
                return noResult
            }
            
            flaws += 1
        }
        
        return flaws
    }
    
    private static func forceLowBits(ivs: inout [Int], bits: Int) {
        for index in 0 ..< ivs.count {
            ivs[index] = (ivs[index] & 0b11110) | ((bits >> index) & 1)
        }
    }
}
