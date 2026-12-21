//
//  EntityWriteChanges.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/18/26.
//

import Foundation

/// Bitflags describing automatic modifications applied while writing a ``PKMProtocol`` to a ``SaveFile`` slot
struct EntityWriteChanges: OptionSet {
    let rawValue: Int

    /// No automatic modifications (verbatim write).
    static let none = EntityWriteChanges([])

    /// Ownership/transfer metadata was adapted to the target save file. (e.g., Handling Training, GC region glyphs)
    static let adaptedToSave = EntityWriteChanges(rawValue: 1 << 0)

    /// Move PP was restored to full when depositing into a storage slot that heals PP in-game
    static let ppHealed = EntityWriteChanges(rawValue: 1 << 1)

    /// Form, held item, or mood state was reset because the destination slot doesn't retain it
    /// (e.g., Furfrou & Hoopa in Gen 6, HGSS WalkingMood, LGPE SpiritMood)
    static let formOrMoodReset = EntityWriteChanges(rawValue: 1 << 2)

    /// Missing party stats were calculated for a party-format slot
    static let partyStatsReset = EntityWriteChanges(rawValue: 1 << 3)

    /// Slot-specific format metadata was adjusted (e.g. Gen 1 box level, Gen 3 mail ID)
    static let slotFormatAdjusted = EntityWriteChanges(rawValue: 1 << 4)

    /// Entity checksum was recalculated during serialization because it differed from the stored value
    static let checksumRefreshed = EntityWriteChanges(rawValue: 1 << 5)
    
    /// Save file Pokedex entries were updated
    static let pokedexUpdated = EntityWriteChanges(rawValue: 1 << 6)
    
    /// Save file acquisition or trade record counters were incremented
    static let recordsUpdated = EntityWriteChanges(rawValue: 1 << 7)
}
