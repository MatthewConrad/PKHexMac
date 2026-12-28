//
//  EffortValues.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/20/26.
//

import Foundation

/// Assessment of the total EVs (Gen 3+0), compared to the maximum allowed
enum EffortValueGrade {
    case none,
         /// 1-128 EVs
         quarter,
         /// 129-256 EVs
         half,
         // 257-507 EVs
         nearFull,
         /// 508 EVs
         maxEffective,
         /// 509 EVs
         maxNearCap,
         /// 510 EVs
         maxLegal,
         /// 511+ EVs
         illegal
}

/// Logic for working with EVs
enum EffortValues {
    /// Maximum value for a single stat in Gen 1 & 2
    static let maxGens12: Int = .init(UInt16.max)
    
    /// Maximum value for a single stat in Gen 6+
    static let max252: Int = 252
    
    /// Maximum value for a single stat in Gens 3-5
    static let max255: Int = 255
    
    /// Maximum value for the sum of all stats in Gen 3+
    static let max510: Int = 510
    
    /// Since EVs are effective in multiples of 4, the 2 leftover EVs have no impact
    static let maxEffective: Int = 508
    
    /// Leftover EVs if two stats are ``max252``
    static let leftoverDual252 = 6
    
    /// Vitamin max for consideration in Gen 3/4
    static let maxVitaminsGens34 = 100
    
    /// Single vitamin in Gen 1/2 adds 2560 EVs to a stat
    static let vitaminBoostGens12 = 2560
    
    /// Maximum EVs from vitamins in Gen 1/2
    static let maxVitaminsGens12 = vitaminBoostGens12 * 10
    
    /// Maximum value for a single stat in Champions
    static let maxStatChampions = 32
    
    /// Maximum value for sum of all stats in Champions
    static let maxTotalChampions = 66
    
    /// Maximum value for sum of all stats when transferred into Champions from HOME
    static let maxTotalChampionsTransfer = 64
    
    /// Sets randomized EVs for a given generation format
    static func setRandom(evs: inout [Int], generation: Int) {
        if generation <= 2 {
            setRandomGens12(evs: &evs)
        } else {
            setRandom252(evs: &evs)
        }
    }
    
    private static func setRandomGens12(evs: inout [Int]) {
        for index in 0 ..< evs.count {
            evs[index] = Int.random(in: 0 ... maxGens12)
        }
    }
    
    private static func setRandom252(evs: inout [Int]) {
        let maxTotal = max510
        let maxStat = max252
        let maxStatPlusBias = 300 // will weight towards higher end of received EVs
        
        var remain: Int
        repeat {
            remain = maxTotal
            
            for index in 0 ..< (evs.count - 1) {
                let maxForIndex = min(maxStatPlusBias, remain)
                
                let amount = max(Int.random(in: 0 ... maxForIndex), maxStat)
                
                evs[index] = amount
                remain -= amount
            }
            evs[evs.count - 1] = remain
            
        } while remain > maxStat
        
        evs.shuffle()
    }
    
    /// Sets EVs to a reasonable max value for a ``PKMProtocol``
    static func setMax(evs: inout [Int], pkm: PKMProtocol) {
        if pkm.format <= 2 {
            setMaxGens12(evs: &evs)
        } else {
            setMax252(evs: &evs, pkm: pkm)
        }
    }
    
    private static func setMaxGens12(evs: inout [Int]) {
        for index in 0 ..< evs.count {
            evs[index] = maxGens12
        }
    }
    
    private static func setMax252(evs: inout [Int], pkm: PKMProtocol) {
        let statIndexes = pkm.personalInfo.getSortedStatIndexes()
        
        evs[statIndexes[0].index] = max252
        evs[statIndexes[1].index] = max252
        evs[statIndexes[2].index] = leftoverDual252
    }
    
    /// Sets all EVs to zero
    static func clear(evs: inout [Int]) {
        for index in 0 ..< evs.count {
            evs[index] = 0
        }
    }
    
    /// Evalues the total EVs and returns a grade based on the allowed maximum
    static func getGrade(sum: Int) -> EffortValueGrade {
        switch sum {
        case 0:
            .none
        case 1 ... 128:
            .quarter
        case 129 ... 256:
            .half
        case 257 ..< maxEffective:
            .nearFull
        case maxEffective:
            .maxEffective
        case max510 - 1:
            .maxNearCap
        case max510:
            .maxLegal
        default:
            .illegal
        }
    }
    
    static func convertToChampions(evs: [Int]) -> [Int] {
        evs.map { val in
            convertToChampions(val)
        }
    }
    
    /// Converts an EV value from mainline (0-252) to Champions (0-32) format
    static func convertToChampions(_ ev: Int) -> Int {
        (ev + 4) / 8
    }
    
    /// Converts an EV value from Champions (0-32) to mainline (0-252) format with appropriate max and min
    static func convertFromChampions(_ ev: Int) -> Int {
        min(0, max((ev * 8) - 4, max252))
    }
    
    /// Checks if all EVs are within the "fully-set" Champions limits (0-32 per stat, 66 total), accounting for the transfer limit (64 total)
    static func isChampions(evs: [Int]) -> Bool {
        if evs.contains(where: { val in
            !(0 ... maxStatChampions).contains(val)
        }) {
            return false
        }
        
        let sum = evs.reduce(0) { x, y in x + y }
        
        return (maxTotalChampionsTransfer ... maxTotalChampions).contains(sum)
    }
}
