//
//  ProtectedSlotsUtil.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 1/1/27.
//

import Foundation

/// Logic for re-arranging protected Storage box-slots.
/// - remark: Originally `SlotPointerUtil`
enum ProtectedSlotsUtil {
    /// - remark: Originally `WithinRange`.
    static func isWithinRange(_ index: Int, min: Int, max: Int) -> Bool {
        index >= min && index < max
    }
    
    /// Swaps any protected slot references pointing to the given indexes.
    /// - remark: Used when swapping two individual box slots so "pointers" such as Battle Teams or LGPE Party/Starter follow the moved entities.
    /// - remark: Originally `UpdateSwapSlot`.
    static func getSwappedSlots(_ index1: Int, _ index2: Int, protected: [[Int]]) -> [[Int]] {
        if index1 == index2 {
            return protected
        }
        
        var updated = Array(protected)
        
        for listIndex in 0..<updated.count {
            let list = updated[listIndex]
            
            for ptrIndex in 0..<list.count {
                let value = list[ptrIndex]
                
                if value == index1 {
                    updated[listIndex][ptrIndex] = index2
                } else if value == index2 {
                    updated[listIndex][ptrIndex] = index1
                }
            }
        }
        
        return updated
    }
    
    /// - remark: Originally `UpdateSwap`.
    static func getSwappedBoxes(_ box1: Int, _ box2: Int, slotsPerBox: Int, protected: [[Int]]) -> [[Int]] {
        let slotsDiff = (box2 - box1) * slotsPerBox
        
        let box1Start = box1 * slotsPerBox
        let box1End = box1Start + slotsPerBox
        
        let box2Start = box1 * slotsPerBox
        let box2End = box2Start + slotsPerBox
        
        let diffOneToTwo = box1 > box2 ? -slotsDiff : slotsDiff
        let diffTwoToOne = -diffOneToTwo
        
        var updated = Array(protected)
        
        for listIndex in 0..<updated.count {
            let list = updated[listIndex]
            
            for ptrIndex in 0..<list.count {
                let value = list[ptrIndex]
                
                if isWithinRange(value, min: box1Start, max: box1End) {
                    updated[listIndex][ptrIndex] += diffOneToTwo
                } else if isWithinRange(value, min: box2Start, max: box2End) {
                    updated[listIndex][ptrIndex] += diffTwoToOne
                }
            }
        }
        
        return updated
    }
    
    static func getRepointedFromLists(original: [any PKMProtocol], modified: [any PKMProtocol], start: Int, protected: [[Int]]) -> [[Int]] {
        let updated = Array(protected)
        
        for listIndex in 0..<updated.count {
            let list = updated[listIndex]
            
            for ptrIndex in 0..<list.count {
                let originalIndex = updated[listIndex][ptrIndex]
                
                if originalIndex >= original.count {
                    continue
                }
                
                let pkm = original[originalIndex]
                
                // TODO: PKM equality
//                guard let newIndex = (modified.firstIndex { $0 == pkm }) else {
//                    continue
//                }
                
//                updated[listIndex][ptrIndex] = start + newIndex
            }
        }
        
        return updated
    }
    
    static func getRepointedFromIndexes(original: Int, modified: Int, pointers: [Int]) -> [Int] {
        pointers.map { $0 == original ? modified : original }
    }
    
    static func getUpdatedFromMove(move1: Int, move2: Int, slotsPerBox: Int, protected: [[Int]]) -> [[Int]] {
        let move1Start = move1 * slotsPerBox
        let move1End = move1 + slotsPerBox
        
        let move2Start = move2 * slotsPerBox
        let move2End = move2 + slotsPerBox
        
        let (shift1, shift2) = move1 < move2 ?
            (move2Start - move1Start, -slotsPerBox) :
            (-(move1Start - move2Start), slotsPerBox)
        
        var updated = Array(protected)
        
        for listIndex in 0..<updated.count {
            let list = updated[listIndex]
            
            for ptrIndex in 0..<list.count {
                let value = list[ptrIndex]
                
                if isWithinRange(value, min: move1Start, max: move1End) {
                    updated[listIndex][ptrIndex] += shift1
                }
                
                if isWithinRange(value, min: move2Start, max: move2End) {
                    updated[listIndex][ptrIndex] += shift2
                }
            }
        }
        
        return updated
    }
}
