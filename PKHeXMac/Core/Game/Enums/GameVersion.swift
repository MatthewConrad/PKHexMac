//
//  GameVersion.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

/// Game Version ID enum shared between actual Version IDs and lumped version groupings.
enum GameVersion: Int, CaseIterable, Comparable {
    case

        // MARK: Method empty arguments & result indication

        anyGame = 0,
        unknown = -1,
        invalidGame = -2,

        // The following values are IDs stored within PKM data, and can also identify individual games.

        // MARK: Gen3

        sapphire = 1,
        ruby = 2,
        emerald = 3,
        fireRed = 4,
        leafGreen = 5,
        colosseumXD = 15,

        // MARK: Gen4

        diamond = 10,
        pearl = 11,
        platinum = 12,
        heartGold = 7,
        soulSilver = 8,
        battleRevolution = 16,

        // MARK: Gen5

        white = 20,
        black = 21,
        white2 = 22,
        black2 = 23,

        // MARK: Gen6

        x = 24,
        y = 25,
        alphaSapphire = 26,
        omegaRuby = 27,

        // MARK: Gen7

        sun = 30,
        moon = 31,
        ultraSun = 32,
        ultraMoon = 33,

        go = 34,

        // MARK: 3DS Virtual Console Gen1

        red = 35,
        green = 36,

        blue = 37,
        yellow = 38,

        // MARK: 3DS Virtual Console Gen2

        gold = 39,
        silver = 40,
        crystal = 41,

        // MARK: Nintendo Switch

        letsGoPikachu = 42,
        letsGoEevee = 43,
        sword = 44,
        shield = 45,
        //     HOME = 46,
        legendsArceus = 47,
        brilliantDiamond = 48,
        shiningPearl = 49,
        scarlet = 50,
        violet = 51,
        legendsZA = 52,
        champions = 53,
        winds = 54,
        waves = 55,
        fireRedSwitch = 56,
        leafGreenSwitch = 57,

        // MARK: Game Groupings

        /// Red & Blue (LINKME: Sav1 identifier); see also: ``GameVersion/red``, ``GameVersion/green``, ``GameVersion/blue``
        RB,
        /// Red/Blue/Yellow (LINKME: Sav1 identifier); see also: ``GameVersion/red``, ``GameVersion/green``, ``GameVersion/blue``, ``GameVersion/yellow``
        RBY,
        /// Gold & Silver (LINKME: Sav2 identifier); see also: ``GameVersion/gold``, ``GameVersion/silver``
        GS,
        /// Gold/Silver/Crystal (LINKME: Sav2 identifier); see also: ``GameVersion/gold``, ``GameVersion/silver``, ``GameVersion/crystal``
        GSC,
        /// Ruby & Sapphire (LINKME: Sav3 identifier); see also: ``GameVersion/ruby``, ``GameVersion/sapphire``
        RS,
        /// Ruby/Sapphire/Emerald (LINKME: Sav2 identifier); see also: ``GameVersion/ruby``, ``GameVersion/sapphire``, ``GameVersion/emerald``
        RSE,
        /// FireRed/LeafGreen (LINKME: Sav3FRLG identifier); see also: ``GameVersion/fireRed``, ``GameVersion/leafGreen``
        FRLG,
        /// Pokémon Box Ruby & Sapphire (LINKME: Sav3RSBox identifier)
        RSBOX,
        /// Colosseum (LINKME: Sav3Colosseum identifier); see also: ``GameVersion/colosseumXD``
        /// - remark: Also used to mark XD-only origin as they share a version ID.
        COLO,
        /// Pokémon XD (LINKME: Sav3XD identifier); see also: ``GameVersion/colosseumXD``
        /// - remark: Also used to mark Colosseum-only origin as they share a version ID.
        XD,
        /// Diamond & Pearl (LINKME: Sav4DP identifier); see also: ``GameVersion/diamond``, ``GameVersion/pearl``
        DP,
        /// Pokémon Diamond/Pearl/Platinum; see also: ``GameVersion/diamond``, ``GameVersion/pearl``, ``GameVersion/platinum``
        /// - remark: Used to lump data from associated games as they share data assets.
        DPPt,
        /// HeartGold & SoulSilver (LINKME: Sav4HGSS identifier); see also: ``GameVersion/heartGold``, ``GameVersion/soulSilver``
        HGSS,
        /// Black & White; see also: ``GameVersion/black``, ``GameVersion/white``
        /// - remark: Used to lump data from associated games as they share data assets.
        BW,
        /// Black 2 & White 2; see also: ``GameVersion/black2``, ``GameVersion/white2``
        /// - remark: Used to lump data from associated games as they share data assets.
        B2W2,
        /// X & Y; see also: ``GameVersion/x``, ``GameVersion/y``
        /// - remark: Used to lump data from associated games as they share data assets.
        XY,
        /// Omega Ruby & Alpha Sapphire Demo (LINKME: Sav6AODemo identifier); see also: ``GameVersion/ORAS`
        ORASDEMO,
        /// Omega Ruby & Alpha Sapphire; see also: ``GameVersion/omegaRuby``, ``GameVersion/alphaSapphire``
        /// - remark: Used to lump data from associated games as they share data assets.
        ORAS,
        /// Sun & Moon; see also: ``GameVersion/sun``, ``GameVersion/moon``
        /// - remark: Used to lump data from associated games as they share data assets.
        SM,
        /// Ultra Sun & Ultra Moon; see also: ``GameVersion/ultraSun``, ``GameVersion/ultraMoon``
        /// - remark: Used to lump data from associated games as they share data assets.
        USUM,
        /// Let's Go Pikachu & Eevee; see also: ``GameVersion/letsGoPikachu``, ``GameVersion/letsGoEevee``
        /// - remark: Used to lump data from associated games as they share data assets.
        GG,
        /// Sword & Shield; see also: ``GameVersion/sword``, ``GameVersion/shield``
        /// - remark: Used to lump data from associated games as they share data assets.
        SWSH,
        /// Brilliant Diamond & Shining Pearl; see also: ``GameVersion/brilliantDiamond``, ``GameVersion/``
        /// - remark: Used to lump data from associated games as they share data assets.
        BDSP,
        /// Scarlet & Violet; see also: ``GameVersion/scarlet``, ``GameVersion/violet``
        /// - remark: Used to lump data from associated games as they share data assets.
        SV,
        /// Generation 1 Games; see also: ``GameVersion/RBY``
        gen1,
        /// Generation 2 Games; see also: ``GameVersion/GSC``
        gen2,
        /// Generation 3 Games; see also:  ``GameVersion/RSE``, ``GameVersion/FRLG``
        gen3,
        /// Generation 4 Games; see also: ``GameVersion/DPPt``, ``GameVersion/HGSS``
        gen4,
        /// Generation 5 Games; see also: ``GameVersion/BW``, ``GameVersion/B2W2``
        gen5,
        /// Generation 6 Games; see also: ``GameVersion/XY``, ``GameVersion/ORAS``
        gen6,
        /// Generation 7 Games on the Nintendo 3DS; see also: ``GameVersion/SM``, ``GameVersion/USUM``
        gen7,
        /// Generation 7 Games on the Nintendo Switch; see also: ``GameVersion/GG``, ``GameVersion/go``
        gen7b,
        /// Generation 8 Games; see also: ``GameVersion/SWSH``, ``GameVersion/BDSP``, ``GameVersion/legendsArceus``
        gen8,
        /// Generation 9 Games; see also: ``GameVersion/SV``
        gen9,
        /// Pocket Monsters Stadium data origin identifier
        stadiumJ,
        /// Pokémon Stadium data origin identifier
        stadium,
        /// Pokémon Stadium 2 data origin identifier
        stadium2,
        /// Emerald & FireRed & LeafGreen version group
        EFL

    /// Most recent Version ID utilized by official games
    /// - remark: Originally from Game/GameUtil
    static var HighestGameId: GameVersion = .init(rawValue: GameVersion.RB.rawValue - 1)!

    static func < (lhs: GameVersion, rhs: GameVersion) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    /// Checks if the Game Version contains a given version
    /// - parameters:
    ///     - game: the Game Version to check that `self` contains
    /// - remark: Originally from Game/GameUtil
    func contains(game: GameVersion) -> Bool {
        if self == game || self == .anyGame {
            return true
        }

        switch self {
        case .RB:
            return [.red, .blue, .green].contains(game)
        case .RBY, .stadium:
            return GameVersion.RB.contains(game: game) || game == .yellow
        case .gen1:
            return GameVersion.RBY.contains(game: game) || game == .stadium
        case .GS:
            return [.gold, .silver].contains(game)
        case .GSC, .stadium2:
            return GameVersion.GS.contains(game: game) || game == .crystal
        case .gen2:
            return GameVersion.GSC.contains(game: game) || game == .stadium2
        case .RS:
            return [.ruby, .sapphire].contains(game)
        case .RSE:
            return GameVersion.RS.contains(game: game) || game == .emerald
        case .FRLG:
            return [.fireRed, .leafGreen].contains(game)
        case .COLO, .XD:
            return game == .colosseumXD
        case .colosseumXD:
            return [.COLO, .XD].contains(game)
        case .RSBOX:
            return GameVersion.RSE.contains(game: game) || GameVersion.FRLG.contains(game: game)
        case .gen3:
            return GameVersion.RSBOX.contains(game: game) || GameVersion.colosseumXD.contains(game: game) || game == .RSBOX
        case .DP:
            return [.diamond, .pearl].contains(game)
        case .HGSS:
            return [.heartGold, .soulSilver].contains(game)
        case .DPPt:
            return GameVersion.DP.contains(game: game) || game == .platinum
        case .gen4:
            return GameVersion.DPPt.contains(game: game) || GameVersion.HGSS.contains(game: game) || game == .battleRevolution
        case .BW:
            return [.black, .white].contains(game)
        case .B2W2:
            return [.black2, .white2].contains(game)
        case .gen5:
            return GameVersion.BW.contains(game: game) || GameVersion.B2W2.contains(game: game)
        case .XY:
            return [.x, .y].contains(game)
        case .ORAS:
            return [.omegaRuby, .alphaSapphire].contains(game)
        case .gen6:
            return GameVersion.XY.contains(game: game) || GameVersion.ORAS.contains(game: game)
        case .SM:
            return [.sun, .moon].contains(game)
        case .USUM:
            return [.ultraSun, .ultraMoon].contains(game)
        case .GG:
            return [.letsGoPikachu, .letsGoEevee].contains(game)
        case .gen7:
            return GameVersion.SM.contains(game: game) || GameVersion.USUM.contains(game: game)
        case .gen7b:
            return GameVersion.GG.contains(game: game) || game == .go
        case .SWSH:
            return [.sword, .shield].contains(game)
        case .BDSP:
            return [.brilliantDiamond, .shiningPearl].contains(game)
        case .gen8:
            return GameVersion.SWSH.contains(game: game) || GameVersion.BDSP.contains(game: game) || game == .legendsArceus
        case .SV:
            return [.scarlet, .violet].contains(game)
        case .gen9:
            return GameVersion.SV.contains(game: game) || game == .legendsZA || game == .champions
        default:
            return false
        }
    }

    /// Indiicates if the Game Version value is a game value or an aggregate indicator
    /// - returns: Whether the Game Version represents a valid game.
    /// - remark: Originally from Game/GameUtil
    func isValidSavedVersion() -> Bool {
        return self > .anyGame && self < .HighestGameId
    }

    /// Coalesces group versions into a single version contained in that group.
    func getSingleVersion() -> GameVersion {
        if self.isValidSavedVersion() {
            return self
        }

        let singleVersions = GameVersion.allCases.filter { $0 >= .sapphire && $0 < GameVersion.HighestGameId && $0 != .blue }

        var game: GameVersion
        repeat {
            game = singleVersions.randomElement() ?? .unknown
        } while !self.contains(game: game)

        return game
    }

    /// Gets all possible GameVersion values representing games
    /// - returns: An array of valid game versions, roughly by most recent games first
    /// - remark: Originally from Game/GameUtil
    static func getValidGameVersions() -> [GameVersion] {
        let all: [GameVersion] = GameVersion.allCases
        let valid = all.filter { $0.isValidSavedVersion() }

        return valid.reversed()
    }

    ///  Determines the Version Grouping of an input Version ID
    /// - returns: Version Group ID or `InvalidGame` if type cannot be determined
    /// - remark: Originally from Game/GameUtil
    func getMetLocationVersionGroup() -> GameVersion {
        switch self {
        // side games
        case .colosseumXD:
            return .colosseumXD
        case .go:
            return .go
        // Virtual Console transfers
        case .red, .blue, .yellow, .green, .gold, .silver, .crystal:
            return .USUM
        // Gen2
        case .GS, .GSC:
            return .GSC
        // Gen3
        case .ruby, .sapphire:
            return .RS
        case .emerald:
            return .emerald
        case .fireRed, .leafGreen:
            return .fireRed
        // Gen4
        case .diamond, .pearl:
            return .DP
        case .platinum:
            return .platinum
        case .heartGold, .soulSilver:
            return .HGSS
        // Gen5
        case .black, .white:
            return .BW
        case .black2, .white2:
            return .B2W2
        // Gen6
        case .x, .y:
            return .XY
        case .omegaRuby, .alphaSapphire:
            return .ORAS
        // Gen7
        case .sun, .moon:
            return .SM
        case .ultraSun, .ultraMoon:
            return .USUM
        case .letsGoPikachu, .letsGoEevee:
            return .GG
        // Gen8
        case .sword, .shield:
            return .SWSH
        case .brilliantDiamond, .shiningPearl:
            return .BDSP
        case .legendsArceus:
            return .legendsArceus
        // Gen9
        case .scarlet, .violet:
            return .SV
        default:
            return .invalidGame
        }
    }

    /// Gets a version ID from the end of that Generation
    /// - parameters:
    ///   - generation: an `Int` representing the generation
    /// - remark: Originally from Game/GameUtil
    static func getVersion(generation: Int) -> GameVersion {
        switch generation {
        case 1:
            return .RBY
        case 2:
            return .crystal
        case 3:
            return .emerald
        case 4:
            return .soulSilver
        case 5:
            return .white2
        case 6:
            return .alphaSapphire
        case 7:
            return .ultraMoon
        case 8:
            return .shield
        case 9:
            return .violet
        default:
            return .invalidGame
        }
    }

    /// Gets the Generation the Game Version belongs to.
    /// - returns: An `Int` representing the Generation ID
    /// - remark: Originally from Game/GameUtil
    func getGeneration() -> Int {
        return if GameVersion.gen1.contains(game: self) {
            1
        } else if GameVersion.gen2.contains(game: self) {
            2
        } else if GameVersion.gen3.contains(game: self) {
            3
        } else if GameVersion.gen4.contains(game: self) {
            4
        } else if GameVersion.gen5.contains(game: self) {
            5
        } else if GameVersion.gen6.contains(game: self) {
            6
        } else if GameVersion.gen7.contains(game: self) {
            7
        } else if GameVersion.gen7b.contains(game: self) {
            7
        } else if GameVersion.gen8.contains(game: self) {
            8
        } else if GameVersion.gen9.contains(game: self) {
            9
        } else {
            -1
        }
    }

    /// Translates a main series GameVersion to the corresponding GCVersion.
    /// - returns: A GameCube series `GCVersion` Version ID
    /// - remark: Originally defined in Game/Enums/GCVersion as `GetCXDVersionID`
    func getGCGeneration() -> GCVersion {
        switch self {
        case .sapphire:
            return GCVersion.sapphire
        case .ruby:
            return GCVersion.ruby
        case .emerald:
            return GCVersion.emerald
        case .fireRed:
            return GCVersion.fireRed
        case .leafGreen:
            return GCVersion.leafGreen
        case .colosseumXD:
            return GCVersion.colosseumXD
        default:
            return GCVersion.none
        }
    }

    /// Lists the possible versions within the generation.
    /// - parameters:
    ///   - generation: the generation number
    /// - returns: a `GameVersion` array
    static func getVersionsInGeneration(generation: Int) -> [GameVersion] {
        return GameVersion.allCases.filter { $0.getGeneration() == generation }
    }

    /// List of possible versions with the GameValueLimit criteria
    /// - remark: Originally from Game/GameUtil
    func getVersionsWithinRange(limits: GameValueLimit, minGeneration: Int = 0) -> [GameVersion] {
        let max = limits.maxGameVersion

        if max == Legal.MaxGameID_7b {
            return [.go, .letsGoPikachu, .letsGoEevee]
        }

        var validVersions = GameVersion.allCases.filter { (limits.minGameVersion ... max).contains($0) }
        if minGeneration == 0 {
            return validVersions
        }

        if max == Legal.MaxGameID_7 && minGeneration == 7 {
            validVersions = validVersions.filter { $0 != .go }
        }

        // HOME allows up-reach to gen 9
        let maxGeneration = minGeneration >= 8 ? 9 : minGeneration
        return validVersions.filter { $0.getGeneration() <= maxGeneration }
    }

    /// Lists the versions contained within the GameVersion.
    /// - parameters:
    ///   - source: the array to retrieve versions from
    /// - returns: an array of `GameVersion`s contained by the GameVersion
    /// - remark: Originally from Game/GameUtil
    func getVersionsWithinRange(source: [GameVersion]) -> [GameVersion] {
        return source.filter { self.contains(game: $0) }
    }

    /// Gets the maximum Species ID for the game version.
    /// - returns: The max valid `Species` for the game version.
    /// - remark: Originally from Game/GameUtil
    func getMaxSpeciesID() -> Int {
        return if GameVersion.gen1.contains(game: self) {
            Legal.MaxSpeciesID_1.rawValue
        } else if GameVersion.gen2.contains(game: self) {
            Legal.MaxSpeciesID_2.rawValue
        } else if GameVersion.gen3.contains(game: self) {
            Legal.MaxSpeciesID_3.rawValue
        } else if GameVersion.gen4.contains(game: self) {
            Legal.MaxSpeciesID_4.rawValue
        } else if GameVersion.gen5.contains(game: self) {
            Legal.MaxSpeciesID_5.rawValue
        } else if GameVersion.gen6.contains(game: self) {
            Legal.MaxSpeciesID_6.rawValue
        } else if GameVersion.SM.contains(game: self) {
            Legal.MaxSpeciesID_7.rawValue
        } else if GameVersion.gen7.contains(game: self) {
            Legal.MaxSpeciesID_7_USUM.rawValue
        } else if GameVersion.gen7b.contains(game: self) {
            Legal.MaxSpeciesID_7b.rawValue
        } else if self == .legendsArceus {
            Legal.MaxSpeciesID_8a.rawValue
        } else if GameVersion.BDSP.contains(game: self) {
            Legal.MaxSpeciesID_8b.rawValue
        } else if GameVersion.gen8.contains(game: self) {
            Legal.MaxSpeciesID_8.rawValue
        } else if GameVersion.gen9.contains(game: self) {
            Legal.MaxSpeciesID_9.rawValue
        } else {
            0
        }
    }
}

/// Game version analogues used by Colosseum/XD instead of the main-series values.
/// - remark: originally defined in Enums/GCVersion
enum GCVersion: Int, CaseIterable, Comparable {
    case none = 0,
         fireRed = 1,
         leafGreen = 2,
         sapphire = 8,
         ruby = 9,
         emerald = 10,
         colosseumXD = 11

    static func < (lhs: GCVersion, rhs: GCVersion) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    /// Translates a GameCube series `GCVersion` Version ID to the corresponding `GameVersion`.
    /// - returns: A main series Version ID
    /// - remark: Originally from Game/GCVersion
    func getG3VersionID() -> GameVersion {
        switch self {
        case .sapphire:
            return GameVersion.sapphire
        case .ruby:
            return GameVersion.ruby
        case .emerald:
            return GameVersion.emerald
        case .fireRed:
            return GameVersion.fireRed
        case .leafGreen:
            return GameVersion.leafGreen
        case .colosseumXD:
            return GameVersion.colosseumXD
        default:
            return .invalidGame
        }
    }
}
