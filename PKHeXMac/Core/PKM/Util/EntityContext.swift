//
//  EntityContext.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

/// "Context" is an existence island; data format restricts the types of changes that can be made (such as evolving).
///
/// Starting in the 8th generation games, entities can move between games with wildly different evolution rules.
/// Previous implementations of a "Format Generation" were unable to differentiate if a class object was present in one of these different-rule contexts.
/// The "Format Generation" is still a useful generalization to check if certain fields are present in the entity data, or if certain mutations are possible.
enum EntityContext: Int, CaseIterable, Comparable {
    // Generation numerically so we can cast to and from int for most cases.
    case none = 0,
         gen1 = 1,
         gen2 = 2,
         gen3 = 3,
         gen4 = 4,
         gen5 = 5,
         gen6 = 6,
         gen7 = 7,
         gen8 = 8,
         gen9 = 9,

         // internal separator to pivot between adjacent contexts
         splitInvalid,
         // Let's Go
         gen7b,
         // Legends Arceus
         gen8a,
         // BDSP
         gen8b,
         // Legends ZA
         gen9a,
         // internal separator to bounds check count
         maxInvalid

    static func < (lhs: EntityContext, rhs: EntityContext) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    /// Gets the genration number of the context
    func generation() -> Int {
        return if self < EntityContext.splitInvalid {
            self.rawValue
        } else if self == EntityContext.gen7b {
            7
        } else if self == EntityContext.gen8a {
            8
        } else if self == EntityContext.gen8b {
            8
        } else {
            -1
        }
    }

    /// checks if the context is a defined value
    func isValid() -> Bool {
        return self != .none && self != .splitInvalid && self < .maxInvalid
    }

    /// get a pre-defined single game version associated with the context
    /// Game ID choice here is the developer's choice; if multiple game sets exist for a context, one from the most recent was chosen.
    func getSingleGameVersion() -> GameVersion {
        return if self == .gen1 {
            GameVersion.red
        } else if self == .gen2 {
            GameVersion.crystal
        } else if self == .gen3 {
            GameVersion.emerald
        } else if self == .gen4 {
            GameVersion.soulSilver
        } else if self == .gen5 {
            GameVersion.white2
        } else if self == .gen6 {
            GameVersion.alphaSapphire
        } else if self == .gen7 {
            GameVersion.ultraMoon
        } else if self == .gen8 {
            GameVersion.shield
        } else if self == .gen9 {
            GameVersion.violet
        } else if self == .gen7b {
            GameVersion.letsGoPikachu
        } else if self == .gen8a {
            GameVersion.legendsArceus
        } else if self == .gen8b {
            GameVersion.brilliantDiamond
        } else {
            GameVersion.unknown
        }
    }

    /// Gets the game console associated with the context
    func getConsole() -> GameConsole {
        switch self {
        case .gen1, .gen2:
            return GameConsole.GB
        case .gen3:
            return GameConsole.GBA
        case .gen4, .gen5:
            return GameConsole.NDS
        case .gen6, .gen7:
            return GameConsole._3DS
        default:
            return GameConsole.NX
        }
    }

    /// Gets the corresponding lumped GameVersion for the context.
    func getVersionLump() -> GameVersion {
        switch self {
        case .gen1:
            return GameVersion.gen1
        case .gen2:
            return GameVersion.gen2
        case .gen3:
            return GameVersion.gen3
        case .gen4:
            return GameVersion.gen4
        case .gen5:
            return GameVersion.gen5
        case .gen6:
            return GameVersion.gen6
        case .gen7:
            return GameVersion.gen7
        case .gen8:
            return GameVersion.gen8
        case .gen9:
            return GameVersion.gen9
        case .gen7b:
            return GameVersion.gen7b
        case .gen8a:
            return GameVersion.legendsArceus
        case .gen8b:
            return GameVersion.BDSP
        default:
            return GameVersion.unknown
        }
    }

    /// Gets all GameVersion values within the context.
    func getVersionsWithin(source: [GameVersion]) -> [GameVersion] {
        return self.getVersionLump().getVersionsWithinRange(source: source)
    }

    /// Gets the corresponding EntityContext for a given GameVerson
    /// - parameters:
    ///     - version: a `GameVersion` to get the context for
    /// - returns: the `EntityContext`
    static func getContext(version: GameVersion) -> EntityContext {
        switch version {
        case GameVersion.letsGoPikachu, GameVersion.letsGoEevee, GameVersion.go:
            return .gen7b
        case GameVersion.legendsArceus:
            return .gen8a
        case GameVersion.brilliantDiamond, GameVersion.shiningPearl:
            return .gen8b
        default:
            return EntityContext(rawValue: version.getGeneration()) ?? .none
        }
    }
}
