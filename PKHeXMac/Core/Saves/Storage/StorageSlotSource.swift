//
//  StorageSlotSource.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/31/26.
//

import Foundation

struct StorageSlotSource: OptionSet {
    let rawValue: Int
    
    static let none = StorageSlotSource([])
    
    static let party = StorageSlotSource(rawValue: 1 << 0)
    static let party1 = StorageSlotSource(rawValue: party.rawValue << 0)
    static let party2 = StorageSlotSource(rawValue: party.rawValue << 1)
    static let party3 = StorageSlotSource(rawValue: party.rawValue << 2)
    static let party4 = StorageSlotSource(rawValue: party.rawValue << 3)
    static let party5 = StorageSlotSource(rawValue: party.rawValue << 4)
    static let party6 = StorageSlotSource(rawValue: party.rawValue << 5)
    
    static let battleTeam = StorageSlotSource(rawValue: 1 << 6)
    static let battleTeam1 = StorageSlotSource(rawValue: battleTeam.rawValue << 0)
    static let battleTeam2 = StorageSlotSource(rawValue: battleTeam.rawValue << 1)
    static let battleTeam3 = StorageSlotSource(rawValue: battleTeam.rawValue << 2)
    static let battleTeam4 = StorageSlotSource(rawValue: battleTeam.rawValue << 3)
    static let battleTeam5 = StorageSlotSource(rawValue: battleTeam.rawValue << 4)
    static let battleTeam6 = StorageSlotSource(rawValue: battleTeam.rawValue << 5)
    
    static let starter = StorageSlotSource(rawValue: 1 << 29)
    static let locked = StorageSlotSource(rawValue: 1 << 30)
    
    /// Gets the Battle Team ID the option belongs to.
    /// - remark: Originally `IsBattleTeam`
    func getBattleTeam() -> Int? {
        let teams: [StorageSlotSource] = [.battleTeam1, .battleTeam2, .battleTeam3, .battleTeam4, .battleTeam5, .battleTeam6]
        
        for index in 0 ..< teams.count {
            if self.contains(teams[index]) {
                return index
            }
        }
        
        return nil
    }
    
    /// Gets the Party Slot index the option belongs to.
    /// - remark: Originally `IsParty`
    func getParty() -> Int? {
        let slots: [StorageSlotSource] = [.party1, .party2, .party3, .party4, .party5, .party6]
        
        for index in 0 ..< slots.count {
            if self.contains(slots[index]) {
                return index
            }
        }
        
        return nil
    }
    
    /// Checks to see if the source prevents the corresponding slot from being overwritten.
    func isOverwriteProtected() -> Bool {
        if self.contains(.locked) || self.contains(.starter) {
            return true
        }
        
        return self.getBattleTeam() != nil
    }
}
