//
//  EntityImportSettings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

/// Option to enable/disable conditional updates when adapting or importing to a save file.
enum EntityImportOption: UInt8 {
    case useDefault,
         enable,
         disable
}

/// Bitflags to control automatic modifications applied when writing or adapting a ``PKMProtocol`` to a ``SaveFile``
struct EntityImportFlags: OptionSet {
    let rawValue: Int

    /// No automatic modifications (verbatim write).
    static let none = EntityImportFlags([])

    /// Adapt entity ownership/transfer metadata to the save file. (e.g., Handling Training, GC region glyphs)
    static let adapt = EntityImportFlags(rawValue: 1 << 0)

    /// Apply in-game storage slot conditioning (e.g., heal PP on box deposit, revert box-incompatible forms/moods, etc.)
    static let condition = EntityImportFlags(rawValue: 1 << 1)

    /// Recalculate the entity checksum during serialization.
    static let checksum = EntityImportFlags(rawValue: 1 << 2)

    /// Register the entity in the save file's Pokedex
    static let dex = EntityImportFlags(rawValue: 1 << 3)

    /// Increment save file acquisition or trade record encounters for the entity
    static let records = EntityImportFlags(rawValue: 1 << 4)

    /// In-save storage transition rules (slot conditioning + checksum refresh only)
    static let slotTransition: EntityImportFlags = [.condition, .checksum]

    /// All automatic adaptation, conditioning, checksum refresh, Pokedex, and record updates enabled.
    static let all: EntityImportFlags = [.adapt, .condition, .checksum, .dex, .records]

    static var defaultFlags: EntityImportFlags = .all
}

/// Per-operation override mask over ``SaveFile/defaultImportFlags`` when adapting or writing a ``PKMProtocol``
struct EntityImportSettings {
    let enable: EntityImportFlags
    let disable: EntityImportFlags

    /// Writes entity data verbatim with no automatic modifications.
    static let verbatim: EntityImportSettings = .init(enable: .none, disable: .all)

    /// Disables all automatic entity and save updates; equivalent to ``EntityImportSettings/verbatim``
    static let none: EntityImportSettings = .verbatim

    /// Applies only in-game slot-storage conditioning and checksum refresh, without modifying ownership, Dex, or record encounters.
    /// Intended for in-save moves across different slot types (e.g., Party -> Box)
    static let slotTransition: EntityImportSettings = .init(enable: .none, disable: [.adapt, .dex, .records])

    /// Enables all automatic modifications.
    static let all: EntityImportSettings = .init(enable: .all, disable: .none)

    static let defaultSettings: EntityImportSettings = fromFlags(EntityImportFlags.defaultFlags)

    /// Creates settings explicitly forcing every flag to match `flags`, disabling any flag not set
    static func fromFlags(_ flags: EntityImportFlags) -> EntityImportSettings {
        .init(enable: flags, disable: .all.subtracting(flags))
    }

    /// Returns a copy of the settings with the specified flags explicitly enabled
    func with(_ flags: EntityImportFlags) -> EntityImportSettings {
        .init(enable: enable.union(flags), disable: disable.subtracting(flags))
    }

    /// Returns a copy of the settings with the specified flags explicitly disabled
    func without(_ flags: EntityImportFlags) -> EntityImportSettings {
        .init(enable: enable.subtracting(flags), disable: disable.union(flags))
    }

    /// Resolves the override mask against `defaults` into a concrete `EntityImportFlags`
    func resolve(defaults: EntityImportFlags) -> EntityImportFlags {
        [defaults.subtracting(disable), enable]
    }

    // TODO: ToString()
}
