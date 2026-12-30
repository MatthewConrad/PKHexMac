//
//  GameStrings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/7/24.
//

import Foundation

@Observable class GameStrings: BasicStrings {
    // MARK: PKM Info
    
    var species: [String]
    var items: [String]
    var moves: [String]
    var abilities: [String]
    var types: [String]
    var natures: [String]
    var forms: [String]
    
    var memories: [String]
    var generalLocations: [String]
    var feelingsGen6: [String]
    var feelingsGen8: [String]
    var intensities: [String]
    
    var trainingBags: [String]
    var trainingStages: [String]
    var characteristics: [String]
    
    var groundTileTypes: [String]
    var balls: [String]
    var games: [String]
    var pokeBlocks: [String]
    var ribbons: [String]
    
    var eggName: String
    
    // MARK: Items
    
    var g1Items: [String]
    var g2Items: [String]
    var g3Items: [String]
    var g3ColoItems: [String]
    var g3XDItems: [String]
    var g4Items: [String]
    
    // MARK: Met Locations

    var locationsGen2: LocationSet0
    var locationsGen3: LocationSet0
    var locationsCXD: LocationSet0
    
    var locationsGen4: LocationSet4
    
    var locationsGen5: LocationSet6
    var locationsGen6: LocationSet6
    var locationsGen7: LocationSet6
    var locationsGen7b: LocationSet6
    var locationsGen8: LocationSet6
    var locationsGen8a: LocationSet6
    var locationsGen8b: LocationSet6
    var locationsGen9: LocationSet6
    var locationsGen9a: LocationSet6
    
    // MARK: Miscellaneous
    
    var wallpaperNames: [String]
    var puffs: [String]
    var walkerCourses: [String]
    
    var undergroundGoods: [String]
    var undergroundSpheres: [String]
    var undergroundTraps: [String]
    var undergroundTreasures: [String]
    
    var safariBlocks: [String]
    
    var seals: [String]
    var accessories: [String]
    var backdrops: [String]
    var poketchApps: [String]
    
    var console3DS: [String]
    var languageNames: [String]
    
    var wondercard7: [String]
    var wondercard8: [String]
    var wondercard9: [String]
    
    var donutFlavor: [String]
    var donutName: [String]
    
    var ribbonStrings: RibbonStrings
    var hiddenPowerTypes: [String] {
        Array(types[1 ..< (1 + HiddenPower.typeCount)])
    }
    
    var language: LanguageID
    var languageFilePrefix: String
    
    let npc = "NPC"
    let emptyIndex = "---"
    
    private static let ballItemIDs: [Int] = [
        0000, 0001, 0002, 0003, 0004, 0005, 0006, 0007, 0008, 0009,
        0010, 0011, 0012, 0013, 0014, 0015, 0016, 0492, 0493, 0494,
        0495, 0496, 0497, 0498, 0499, 0576, 0851,
        1785, 1710, 1711,
        1712, 1713, 1746, 1747, 1748, 1749, 1750, 1771,
    ]
    
    init(languagePrefix: String) {
        languageFilePrefix = languagePrefix
        language = GameLanguage.getLanguage(lang: languagePrefix)
        
        let get = GameStrings.generateGetForPrefix(languagePrefix)
        
        let speciesList = get("Species")
        species = speciesList
        
        let itemsList = get("Items")
        items = itemsList
        
        var movesList = get("Moves")
        
        for index in 622 ..< 658 {
            debugPrint("fuck? \(index) | count \(movesList.count)")
            let isPhysicalZMove = (index & 1) == 0
            movesList[index] += isPhysicalZMove ? " (P)" : " (S)"
        }
        
        moves = movesList
        
        abilities = get("Abilities")
        types = get("Types")
        natures = get("Natures")
        forms = get("Forms")
        eggName = speciesList[0]
        
        memories = get("Memories")
        generalLocations = get("GenLoc")
        feelingsGen6 = get("Feeling6")
        feelingsGen8 = get("Feeling")
        intensities = get("Intensity")
        
        trainingBags = get("TrainingBag")
        trainingStages = get("SuperTraining")
        characteristics = get("Character")
        
        groundTileTypes = get("GroundTile")
        
        let ballIDs = GameStrings.ballItemIDs
        var ballsList = Array(repeating: "", count: ballIDs.count)
        for index in 0 ..< ballIDs.count {
            ballsList[index] = itemsList[ballIDs[index]]
        }
        
        balls = ballsList
        
        games = get("Games")
        pokeBlocks = get("Pokeblock")
        
        let ribbonsList = get("Ribbons")
        ribbons = ribbonsList
        
        wallpaperNames = get("Wallpaper")
        puffs = get("Puff")
        walkerCourses = get("walkercourses")
        
        undergroundGoods = get("uggoods")
        undergroundSpheres = get("ugspheres")
        undergroundTraps = get("ugtraps")
        undergroundTreasures = get("ugtreasures")
        
        safariBlocks = get("safariblocks")
        
        seals = get("seals")
        accessories = get("acessories")
        backdrops = get("backdrops")
        poketchApps = get("poketchapps")
        
        console3DS = get("console3ds")
        languageNames = get("language")
        
        wondercard7 = get("wondercard7")
        wondercard8 = get("wondercard8")
        wondercard9 = get("wondercard9")
        
        donutFlavor = get("donutFlavor")
        donutName = get("donutName")
        
        g1Items = get("ItemsG1")
        g2Items = get("ItemsG2")
        g3Items = get("ItemsG3")
        
        let g3ItemsList = get("ItemsG3")
        g3Items = g3ItemsList
        g3ColoItems = GameStrings.combineGen3GCItems(gen3Items: g3ItemsList, gcItems: get("ItemsG3Colosseum"))
        g3XDItems = GameStrings.combineGen3GCItems(gen3Items: g3ItemsList, gcItems: get("ItemsG3XD"))
        g4Items = GameStrings.combineGen4MailItems(items: itemsList, mailItems: get("Mail4"))
        
        locationsGen2 = LocationSet0(met0: get("gsc_00000"))
        locationsGen3 = LocationSet0(met0: get("rsefrlg_00000"))
        
        var cxdMet = get("cxd_00000")
        GameStrings.appendLocationIndex(names: &cxdMet, range: 0 ..< 228)
        locationsCXD = LocationSet0(met0: get("cxd_00000"))
        
        locationsGen4 = GameStrings.getGen4Locations("hgss", get: get)
        locationsGen5 = GameStrings.getGen6Locations("bw2", get: get)
        locationsGen6 = GameStrings.getGen6Locations("xy", get: get)
        
        let locGen7 = GameStrings.getGen6Locations("sm", get: get)
        locationsGen7 = locGen7
        locationsGen7b = GameStrings.getGen6Locations("gg", met3: locGen7.met3, met6: locGen7.met6, get: get)
        locationsGen8 = GameStrings.getGen6Locations("swsh", get: get)
        locationsGen8a = GameStrings.getGen6Locations("la", get: get)
        locationsGen8b = GameStrings.getGen6Locations("bdsp", get: get)
        locationsGen9 = GameStrings.getGen6Locations("sv", get: get)
        locationsGen9a = GameStrings.getGen6Locations("za", get: get)
        
        ribbonStrings = RibbonStrings(lines: ribbonsList)
        
        sanitize()
    }
    
    func sanitize() {
        Sanitizer.sanitizeItemNames(&items, lang: language)
        Sanitizer.sanitizeItemsColosseum(&g3ColoItems)
        
        Sanitizer.sanitizeMetLocations(gen4: &locationsGen4, gen5: &locationsGen5, gen6: &locationsGen6, gen7: &locationsGen7, gen7b: &locationsGen7b, gen8: &locationsGen8, gen8a: &locationsGen8a, gen8b: &locationsGen8b, gen9: &locationsGen9, gen9a: &locationsGen9a, lang: language, species: species, npc: npc, eggName: eggName)
        
        Sanitizer.sanitizeAbilities(&abilities, species: species, forms: forms)
        
        species[0] = emptyIndex
        
        let none = "(\(items[0]))"
        abilities[0] = none
        items[0] = none
        moves[0] = none
        puffs[0] = none
        
        locationsCXD.met0[0] = none
        locationsGen4.met0[0] = none
        locationsGen5.met0[0] = none
        locationsGen6.met0[0] = none
    }
    
    func get(identifier: String) -> [String] {
        GameStrings.generateGetForPrefix(languageFilePrefix)(identifier)
    }
    
    func getItemStrings3(version: GameVersion = .anyGame) -> [String] {
        switch version {
        case .COLO:
            return g3ColoItems
        case .XD:
            return g3XDItems
        default:
            if EReaderBerrySettings.isEnigma {
                return g3Items
            }
            
            var withEnigmaBerry = Array(g3Items)
            withEnigmaBerry[175] = GameStrings.getEnigmaBerryName(lang: language, berryName: EReaderBerrySettings.name)
            return withEnigmaBerry
        }
    }
    
    func getItemStrings8b() -> [String] {
        var strings = Array(items)
        
        let tm = strings[419].prefix(2)
        
        for index in 420 ... 427 {
            strings[index] = "\(tm)\(index - 420 + 93)"
        }
        
        // TMS 93 through 100
        strings[618] += "(-)"
        strings[619] += "(-)"
        strings[620] += "(-)"
        strings[690] += "(-)"
        strings[691] += "(-)"
        strings[692] += "(-)"
        strings[693] += "(-)"
        strings[694] += "(-)"
        
        return strings
    }
    
    func getItemStrings9() -> [String] {
        return []
    }
    
    func getItemStrings9a() -> [String] {
        return []
    }
    
    func getItemStrings(context: EntityContext, version: GameVersion = .anyGame) -> [String] {
        switch context {
        case .gen1:
            g1Items
        case .gen2:
            g2Items
        case .gen3:
            g3Items
        case .gen4:
            g4Items
        case .gen8b:
            getItemStrings8b()
        case .gen9:
            getItemStrings9()
        case .gen9a:
            getItemStrings9a()
        default:
            items
        }
    }
    
    public static func getTransporterName(_ lang: LanguageID) -> String {
        switch lang {
        case .japanese:
            "ポケシフター"
        case .french:
            "Poké Fret"
        case .italian:
            "Pokétransporto"
        case .german:
            "Poképorter"
        case .spanish, .spanishL:
            "Pokétransfer"
        case .korean:
            "포케시프터"
        case .chineseS:
            "宝可传送"
        case .chineseT:
            "寶可傳送"
        default:
            "Poké Transfer"
        }
    }
    
    private static func generateGetForPrefix(_ lang: String) -> (String) -> [String] {
        return { identifier in
            GameLanguage.getStrings(id: identifier, lang: lang, type: "text")
        }
    }
    
    private static func appendLocationIndex(names: inout [String], range: Range<Int>) {
        for index in range {
            if names[index].count != 0 {
                names[index] += " [\(index):000]"
            }
        }
    }
    
    private static func getGen4Locations(_ identifier: String, get: (String) -> [String]) -> LocationSet4 {
        LocationSet4(
            met0: get("\(identifier)_00000"),
            met2: get("\(identifier)_02000"),
            met3: get("\(identifier)_03000")
        )
    }
    
    private static func getGen6Locations(_ identifier: String, get: (String) -> [String]) -> LocationSet6 {
        LocationSet6(
            met0: get("\(identifier)_00000"),
            met3: get("\(identifier)_30000"),
            met4: get("\(identifier)_40000"),
            met6: get("\(identifier)_60000")
        )
    }
    
    private static func getGen6Locations(_ identifier: String, met3: [String], met6: [String], get: (String) -> [String]) -> LocationSet6 {
        LocationSet6(
            met0: get("\(identifier)_00000"),
            met3: met3,
            met4: get("\(identifier)_40000"),
            met6: met6,
        )
    }
    
    private static func combineGen3GCItems(gen3Items: [String], gcItems: [String]) -> [String] {
        var result = Array(repeating: "", count: 500)
        
        result.replaceSubrange(0 ..< gen3Items.count, with: gen3Items)
        result.append(contentsOf: gcItems)
        
        return result
    }

    private static func combineGen4MailItems(items: [String], mailItems: [String]) -> [String] {
        var result = Array(items)
        result.replaceSubrange(137 ..< (137 + mailItems.count), with: mailItems)
        
        return result
    }
    
    private static func getEnigmaBerryName(lang: LanguageID, berryName: String) -> String {
        switch lang {
        case .japanese:
            "\(berryName)のみ"
        case .german:
            "\(berryName)BEERE"
        case .french:
            "BAIE \(berryName)"
        case .italian:
            "BACCA\(berryName)"
        case .spanish, .spanishL:
            "BAYA \(berryName)"
        case .korean:
            "\(berryName)열매"
        case .chineseS:
            "\(berryName)果"
        case .chineseT:
            "\(berryName)果"
        default:
            "\(berryName) BERRY"
        }
    }
}
