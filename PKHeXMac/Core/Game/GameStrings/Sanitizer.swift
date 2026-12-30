//
//  Sanitizer.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/29/26.
//

import Foundation

/// Logic for de-duplication and other modifications to ``GameStrings``.
/// - remark: Originally part of `GameStrings`.
enum Sanitizer {
    static func sanitizeAbilities(_ list: inout [String], species: [String], forms: [String]) {
        // De-duplicate Calyrex abilities
        list[Ability.AsOneI.rawValue] += " \(species[Species.Glastrier.rawValue])"
        list[Ability.AsOneG.rawValue] += " \(species[Species.Spectrier.rawValue])"

        // De-duplicate Ogerpon abilities
        list[Ability.EmbodyAspect0.rawValue] += " \(forms[FormConverter.maskTeal])"
        list[Ability.EmbodyAspect1.rawValue] += " \(forms[FormConverter.maskHearthflame])"
        list[Ability.EmbodyAspect2.rawValue] += " \(forms[FormConverter.maskWellspring])"
        list[Ability.EmbodyAspect3.rawValue] += " \(forms[FormConverter.maskCornerstone])"
    }

    static func sanitizeItemNames(_ list: inout [String], lang: LanguageID) {
        let HM0 = list[425].prefix(3)
        list[426] = "\(HM0)7 (G4)"
        list[427] = "\(HM0)8 (G4)"

        list[456] += " (HG/SS)" // S.S. Ticket
        list[736] += " (OR/AS)" // S.S. Ticket
        list[463] += " (DPPt)" // Storage Key
        list[734] += " (OR/AS)" // Storage Key
        list[476] += " (HG/SS)" // Basement Key
        list[723] += " (OR/AS)" // Basement Key
        list[621] += " (M)" // Xtransceiver
        list[626] += " (F)" // Xtransceiver
        list[629] += " (2)" // DNA Splicers
        list[636] += " (M)" // Dropped Item
        list[637] += " (F)" // Dropped Item
        list[707] += " (2)" // Travel Trunk
        list[713] += " (2)" // Alt Bike
        list[714] += " (2)" // Holo Caster
        list[729] += " (1)" // Meteorite
        list[740] += " (2)" // Contest Costume
        list[751] += " (2)" // Meteorite
        list[771] += " (3)" // Meteorite
        list[772] += " (4)" // Meteorite
        list[842] += " (SM)" // Fishing Rod
        list[945] += " (2)" // Used Solarizer
        list[946] += " (2)" // Used Lunarizer

        list[873] += " (GP/GE)" // S.S. Ticket
        list[459] += " (HG/SS)" // Parcel
        list[467] += " (Pt)" // Secret Key
        list[475] += " (HG/SS)" // Card Key
        list[894] += " (GP)" // Leaf Letter
        list[895] += " (GE)" // Leaf Letter

        list[878] += " (GP/GE)" // Lift Key (Elevator Key=700)
        list[479] += " (HG/SS)" // Lost Item (Dropped Item=636)

        for index in ItemStorage7.pouchZCrystals {
            list[index] += " [Z]"
        }

        list[0121] += " (1)" // Pokémon Box Link
        list[1075] += " (2)" // Pokémon Box Link

        list[1080] += " (SW/SH)" // Fishing Rod

        list[1081] += " (1)" // Rotom Bike
        list[1266] += " (2)" // Rotom Bike
        list[1585] += " (3)" // Rotom Bike
        list[1586] += " (4)" // Rotom Bike

        list[1590] += " (1)" // Reins of Unity
        list[1591] += " (2)" // Reins of Unity
        list[1607] += " (3)" // Reins of Unity

        if lang == .french {
            list[1681] += " (LA)" // Galet Noir       dup with 617 (Dark Stone | Black Tumblestone)
            list[1262] += " (G8)" // Nouilles         dup with 1933 (Noodles | Instant Noodles)
            list[1263] += " (G8)" // Steak Haché      dup with 1925 (Hamburger | Precooked Burger)
        } else if lang == .japanese {
            list[1693] += " (LA)" // むしよけスプレー   dup with 79 (Repel)
            list[1716] += " (LA)" // ビビリだま        dup with 847 (Adrenaline Orb | Scatter Bang)
            list[1717] += " (LA)" // けむりだま        dup with 228 (Smoke Ball | Smoke Bomb)
        }

        list[464] += " (G4)" // Secret Medicine
        list[1763] += " (LA)" // Secret Medicine

        sanitizeItemsLA(&list)
        sanitizeItemsSV(&list)
        sanitizeItemsZA(&list, lang: lang)
    }

    static func sanitizeItemsColosseum(_ list: inout [String]) {
        // Differentiate DNA Samples
        for index in 12 ... 29 {
            list[500 + index] += " (\(String(format: "%02d", index - 11)))"
        }

        // differentiate G3 Card Key from Colo
        list[500 + 10] += " (COLO)"
    }

    static func sanitizeItemsLA(_ list: inout [String]) {
        // Recipes
        list[1784] += " (~)" // Gigaton Ball
        list[1783] += " (~)" // Leaden Ball
        list[1753] += " (~)" // Heavy Ball
        list[1752] += " (~)" // Jet Ball
        list[1751] += " (~)" // Wing Ball
        list[1731] += " (~)" // Twice-Spiced Radish
        list[1730] += " (~)" // Choice Dumpling
        list[1729] += " (~)" // Swap Snack
        list[1677] += " (~)" // Aux Powerguard
        list[1676] += " (~)" // Aux Evasion
        list[1675] += " (~)" // Dire Hit
        list[1674] += " (~)" // Aux Guard
        list[1673] += " (~)" // Aux Power
        list[1671] += " (~)" // Stealth Spray
        list[1670] += " (~)" // Max Elixir
        list[1669] += " (~)" // Max Ether
        list[1668] += " (~)" // Max Revive
        list[1667] += " (~)" // Revive
        list[1666] += " (~)" // Full Heal
        list[1665] += " (~)" // Jubilife Muffin
        list[1664] += " (~)" // Old Gateau
        list[1663] += " (~)" // Superb Remedy
        list[1662] += " (~)" // Fine Remedy
        list[1661] += " (~)" // Remedy
        list[1660] += " (~)" // Full Restore
        list[1659] += " (~)" // Max Potion
        list[1658] += " (~)" // Hyper Potion
        list[1657] += " (~)" // Super Potion
        list[1656] += " (~)" // Potion
        list[1655] += " (~)" // Salt Cake
        list[1654] += " (~)" // Bean Cake
        list[1653] += " (~)" // Grain Cake
        list[1652] += " (~)" // Honey Cake
        list[1650] += " (~)" // Mushroom Cake
        list[1649] += " (~)" // Star Piece
        list[1648] += " (~)" // Sticky Glob
        list[1647] += " (~)" // Scatter Bang
        list[1646] += " (~)" // Smoke Bomb
        list[1644] += " (~)" // Pokéshi Doll
        list[1643] += " (~)" // Feather Ball
        list[1642] += " (~)" // Ultra Ball
        list[1641] += " (~)" // Great Ball
        list[1640] += " (~)" // Poké Ball

        // list
        list[1616] += " (LA)" // Dire Hit
        list[1689] += " (LA)" // Snowball
        list[1710] += " (LA)" // Poké Ball
        list[1711] += " (LA)" // Great Ball
        list[1712] += " (LA)" // Ultra Ball
        list[1748] += " (LA)" // Heavy Ball

        // Key list
        list[1622] += " (-)" // Poké Ball
        list[1765] += " (1)" // Lost Satchel
        list[1766] += " (2)" // Lost Satchel
        list[1767] += " (3)" // Lost Satchel
        list[1768] += " (4)" // Lost Satchel
        list[1769] += " (5)" // Lost Satchel
    }

    static func sanitizeItemsSV(_ list: inout [String]) {
        list[2313] += " (1)" // Academy Bottle
        list[2314] += " (2)" // Academy Bottle
        list[2318] += " (1)" // Academy Cup
        list[2319] += " (2)" // Academy Cup
        list[2323] += " (1)" // Academy Tablecloth
        list[2324] += " (2)" // Academy Tablecloth
        list[2329] += " (1)" // Academy Ball
        list[2330] += " (2)" // Academy Ball
        list[0694] += " (G6-8)" // TM100, not held.

        list[2418] += " (SL)" // Academy Chairs
        list[2419] += " (VL)" // Academy Chairs

        list[1834] += " (1)" // Scarlet Book
        list[1835] += " (1)" // Violet Book
        list[2555] += " (2)" // Scarlet Book
        list[2556] += " (2)" // Violet Book
    }

    static func sanitizeItemsZA(_ list: inout [String], lang: LanguageID) {
        // Seed of Mastery
        list[1622] += " (LA)"
        list[2558] += " (ZA)"
        list[2612] += " (-)" // Cherished Ring (2596), this one is a quest item you cannot actually possess in save file

        // Mouchoir sale
        if lang == .french {
            list[0634] += " (G5)" // Grubby Hanky
            list[2613] += " (ZA)" // Dirty Scarf
        }

        // Canari plushes
        for canariIndex in [2620, 2623, 2626, 2629, 2632] {
            list[canariIndex] += " (1)"
            list[canariIndex + 1] += " (2)"
            list[canariIndex + 2] += " (3)"
        }
    }

    static func sanitizeMetLocations(gen4: inout LocationSet4, gen5: inout LocationSet6, gen6: inout LocationSet6, gen7: inout LocationSet6, gen7b: inout LocationSet6, gen8: inout LocationSet6, gen8a: inout LocationSet6, gen8b: inout LocationSet6, gen9: inout LocationSet6, gen9a: inout LocationSet6, lang: LanguageID, species: [String], npc: String, eggName: String) {
        sanitizeMetGen4(&gen4, npc: npc, eggName: eggName)
        sanitizeMetGen5(&gen5, lang: lang, species: species, npc: npc, eggName: eggName)
        sanitizeMetGen6(&gen6, lang: lang, npc: npc, eggName: eggName)
        sanitizeMetGen7(&gen7, lang: lang, npc: npc, eggName: eggName)
        sanitizeMetGen7b(&gen7b, lang: lang)
        sanitizeMetGen8(&gen8, npc: npc, eggName: eggName)
        sanitizeMetGen8a(&gen8a, lang: lang, npc: npc, eggName: eggName)
        sanitizeMetGen8b(&gen8b, npc: npc, eggName: eggName)
        sanitizeMetGen9(&gen9, npc: npc, eggName: eggName)
        sanitizeMetGen9a(&gen9a)
    }

    static func sanitizeMetGen4(_ set: inout LocationSet4, npc: String, eggName: String) {
        // Victory Road
        set.met0[54] += " (D/P/Pt)"
        set.met0[221] += " (HG/SS)"

        // German language duplicate; handle for all since it can be confused.
        set.met0[104] += " (D/P/Pt)" // Vista Lighthouse
        set.met0[212] += " (HG/SS)" // Lighthouse

        set.met2[1] += " (\(npc))" // Anything from an NPC
        set.met2[2] += " (\(eggName))" // Egg From Link Trade
    }

    static func sanitizeMetGen5(_ set: inout LocationSet6, lang: LanguageID, species: [String], npc: String, eggName: String) {
        let bw = " (B/W)"

        set.met0[36] = "\(set.met0[84])/\(set.met0[36])" // Cold Storage in B/W = PWT in B2/W2

        // Victory Road
        set.met0[40] += bw
        set.met0[134] += " (B2/W2)"

        // B2/W2 entries from 76 to 105 are for Entralink in B/W
        for index in 76 ..< 106 {
            set.met0[index] += bw
        }

        set.met0[2] += " (-)" // Collision between 40002 (legal) and 00002 (illegal) "Faraway place"

        if set.met3[14] == set.met0[69] {
            set.met3[14] = " (-)" // collision between 00069 (legal) and 30014 (illegal) "Entralink"
        }

        set.met3[1] = GameStrings.getTransporterName(lang)
        set.met3[2] += " (\(npc))" // Anything from an NPC
        set.met3[3] += " (\(eggName))" // Link Trade (Egg)

        // Zorua/Zoroark events
        set.met3[10] = "\(species[251]) (\(species[570]) 1)" // Celebi's Zorua Event
        set.met3[11] = "\(species[251]) (\(species[570]) 2)" // Celebi's Zorua Event
        set.met3[12] = "\(species[571]) (1)" // Zoroark
        set.met3[13] = "\(species[571]) (2)" // Zoroark

        set.met6[3] += " (\(eggName))" // Egg Treasure Hunter/Breeder, whatever...

        if lang == .spanishL {
            set.met4[47] += " (-)"
        }

        if lang == .korean {
            set.met4[71] += " (-)" // Pokemon Ranger duplicate, should be Ranger Union
        }
    }

    static func sanitizeMetGen6(_ set: inout LocationSet6, lang: LanguageID, npc: String, eggName: String) {
        // Add in the sub-location if available.
        for index in stride(from: 8, through: 136, by: 2) {
            let nextLoc = set.met0[index + 1]
            if nextLoc.count != 0 {
                set.met0[index + 1] = ""
                set.met0[index] += " (\(nextLoc))"
            }
        }

        set.met0[104] += " (X/Y)" // Victory Road
        set.met0[106] += " (X/Y)" // Pokémon League
        set.met0[202] += " (OR/AS)" // Pokémon League
        set.met0[298] += " (OR/AS)" // Victory Road
        set.met3[1] += " (\(npc)" // Anything from an NPC
        set.met3[2] += " (\(eggName))" // Egg From Link Trade

        // Collision between 40002 (legal) and 00004 (illegal) "Faraway place"
        set.met0[4] += " (-)"

        for index in 63 ... 69 {
            set.met4[index] += " (\(index - 62))"
        }

        if lang == .italian || lang == .spanish || lang == .spanishL {
            for index in 28 ... 35 {
                set.met4[index] += " (-)"
            }
        }
    }

    static func sanitizeMetGen7(_ set: inout LocationSet6, lang: LanguageID, npc: String, eggName: String) {
        // Sun/Moon duplicates
        for index in stride(from: 6, to: set.met0.count, by: 2) {
            if index >= 194, index < 198 {
                continue // Skip unused Island names
            }

            let nextLoc = set.met0[index + 1]
            if nextLoc.count != 0 {
                set.met0[index + 1] = ""
                set.met0[index] += " (\(nextLoc))"
            }
        }

        set.met0[32] += " (2)"
        set.met0[102] += " (2)"

        set.met0[4] += " (-)" // "Faraway place" collision

        if set.met3[12] == set.met4[84] {
            set.met4[84] += " (-)" // collision between 30012 (gen8+, legal) and 40084 (GO, illegal)
        }

        set.met3[1] += " (\(npc)" // Anything from an NPC
        set.met3[2] += " (\(eggName))" // Egg From Link Trade

        for index in 3 ... 6 {
            set.met3[index] += " (-)" // distinguish first set of regions (unused) from second (used)
        }

        for index in 59 ..< 66 {
            set.met4[index] += " (-)" // distinguish Event year dupes
        }

        if lang == .italian || lang == .spanish || lang == .spanishL {
            set.met4[38] += " (-)"
        }
    }

    static func sanitizeMetGen7b(_ set: inout LocationSet6, lang: LanguageID) {
        for index in 48 ..< 55 {
            set.met4[index] += " (-)" // distinguish Event year dupes
        }

        set.met0[2] += " (-)" // "Faraway place" collision
        set.met4[73] += " (-)" // Go, duplicate of 30000's entry

        if lang == .italian || lang == .spanish || lang == .spanishL {
            set.met4[27] += " (-)"
        }
    }

    static func sanitizeMetGen8(_ set: inout LocationSet6, npc: String, eggName: String) {
        // Sw/Sh duplicates
        for index in stride(from: 88, to: set.met0.count, by: 2) {
            let nextLoc = set.met0[index + 1]
            if nextLoc.count != 0 {
                set.met0[index + 1] = ""
                set.met0[index] += " (\(nextLoc))"
            }
        }

        set.met3[1] += " (\(npc)" // Anything from an NPC
        set.met3[2] += " (\(eggName))" // Egg From Link Trade

        for index in 3 ... 6 {
            set.met3[index] += " (-)" // distinguish first set of regions (unused) from second (used)
        }

        set.met3[19] += " (?)" // Kanto for the third time

        for index in 55 ..< 61 {
            set.met4[index] += " (-)" // distinguish Event year dupes
        }

        set.met4[30] += " (-)" // Video game event (in Spanish, etc.), dupe with 39
        set.met4[53] += " (-)" // Pokemon event, dupe with 37

        set.met0[4] += " (-)" // "Faraway place" collision
        set.met4[81] += " (-)" // Go, duplicate of 30000's entry
        set.met4[86] += " (-)" // Go, duplicate of 40000's entry
    }

    static func sanitizeMetGen8a(_ set: inout LocationSet6, lang: LanguageID, npc: String, eggName: String) {
        set.met0[31] += " (2)" // Floaro gardens

        set.met3[1] += " (\(npc)" // Anything from an NPC
        set.met3[2] += " (\(eggName))" // Egg From Link Trade

        for index in 3 ... 6 {
            set.met3[index] += " (-)" // distinguish first set of regions (unused) from second (used)
        }

        set.met3[19] += " (?)" // Kanto for the third time

        set.met4[30] += " (-)" // Video game event (in Spanish, etc.), dupe with 39
        set.met4[53] += " (-)" // Pokemon event, dupe with 37

        set.met4[81] += " (-)" // Go, duplicate of 30000's entry
        set.met4[86] += " (-)" // Go, duplicate of 40000's entry

        if set.met0[4] == set.met4[2] {
            set.met0[4] += " (-)" // "Faraway place" collision
        }

        for index in 55 ... 60 {
            set.met4[index] += " (-)" // distinguish Event year dupes
        }

        if [LanguageID.english, .spanish, .spanishL, .german, .italian, .french].contains(lang) {
            // Final four locations are not nouns, rather the same location reference (at the...) as prior entries.
            set.met0[152] += " (152)" // Galaxy Hall
            set.met0[153] += " (153)" // Front Gate
            set.met0[154] += " (154)" // Farm
            set.met0[155] += " (155)" // Training Grounds
        }
    }

    static func sanitizeMetGen8b(_ set: inout LocationSet6, npc: String, eggName: String) {
        set.met3[1] += " (\(npc)" // Anything from an NPC
        set.met3[2] += " (\(eggName))" // Egg From Link Trade

        deduplicate(&set.met0, group: 00000)
        deduplicate(&set.met3, group: 30000)
        deduplicate(&set.met4, group: 40000)
        deduplicate(&set.met6, group: 60000)

        // GO/HOME, duplicates of 30000's entry
        set.met4[81] += " (-)"
        set.met4[86] += " (-)"
    }

    static func sanitizeMetGen9(_ set: inout LocationSet6, npc: String, eggName: String) {
        set.met0[110] += " (1)" // Area Zero
        set.met0[112] += " (2)" // Area Zero
        set.met0[114] += " (3)" // Area Zero
        set.met0[116] += " (4)" // Area Zero
        set.met0[124] += " (5)" // Area Zero
        set.met0[126] += " (6)" // Area Zero
        set.met0[128] += " (7)" // Area Zero

        set.met0[040] += " (1)" // Casseroya Lake
        set.met0[108] += " (2)" // Casseroya Lake
        set.met0[034] += " (1)" // East Province (Area One)
        set.met0[104] += " (2)" // East Province (Area One)
        set.met0[038] += " (1)" // Glaseado Mountain
        set.met0[042] += " (2)" // Glaseado Mountain
        set.met0[068] += " (3)" // Glaseado Mountain
        set.met0[008] += " (1)" // Mesagoza
        set.met0[072] += " (2)" // Mesagoza
        set.met0[074] += " (3)" // Mesagoza
        set.met0[044] += " (1)" // North Province (Area Three)
        set.met0[102] += " (2)" // North Province (Area Three)
        set.met0[047] += " (1)" // North Province (Area Two)
        set.met0[098] += " (2)" // North Province (Area Two)
        set.met0[016] += " (1)" // South Province (Area Six)
        set.met0[066] += " (2)" // South Province (Area Six)
        set.met0[030] += " (1)" // Tagtree Thicket
        set.met0[106] += " (2)" // Tagtree Thicket
        set.met0[022] += " (1)" // West Province (Area One)
        set.met0[100] += " (2)" // West Province (Area One)
        set.met0[052] += " (1)" // Zero Gate
        set.met0[054] += " (2)" // Zero Gate
        set.met0[118] += " (1)" // Zero Lab
        set.met0[120] += " (2)" // Zero Lab
        set.met0[122] += " (3)" // Zero Lab

        set.met0[144] += " (1)" // Oni Mountain
        set.met0[147] += " (2)" // Oni Mountain
        set.met0[149] += " (3)" // Oni Mountain
        set.met0[150] += " (4)" // Oni Mountain
        set.met0[169] += " (5)" // Oni Mountain

        set.met0[152] += " (1)" // Crystal Pool
        set.met0[154] += " (2)" // Crystal Pool
        set.met0[153] += " (1)" // Oni Mountain Summit
        set.met0[155] += " (2)" // Oni Mountain Summit
        set.met0[164] += " (1)" // Kitakami Wilds
        set.met0[167] += " (2)" // Kitakami Wilds

        set.met0[196] += " (1)" // Area Zero Underdepths
        set.met0[198] += " (2)" // Area Zero Underdepths

        set.met3[1] += " (\(npc)" // Anything from an NPC
        set.met3[2] += " (\(eggName))" // Egg From Link Trade

        for index in 3 ... 6 {
            set.met3[index] += " (-)" // distinguish first set of regions (unused) from second (used)
        }

        set.met3[19] += " (?)" // Kanto for the third time

        for index in 49 ... 54 {
            set.met4[index] += " (-)" // distinguish Event year dupes
        }

        set.met4[27] += " (-)" // Video game event (in Spanish, etc.), dupe with 39
        set.met4[48] += " (-)" // Pokemon event, dupe with 37

        set.met0[4] += " (-)" // "Faraway place" collision

        // GO/HOME, duplicates of 30000's entry
        set.met4[73] += " (-)"
        set.met4[78] += " (-)"
    }

    static func sanitizeMetGen9a(_ set: inout LocationSet6) {
        // Resolve collisions across sets
        set.met0[4] += " (-)" // Faraway Place -- duplicate with 40002
        set.met3[27] += " (-)" // (Laboratory) -- duplicate with 103 in all languages besides English
        set.met3[28] += " (-)" // Wild Zone 11 (30028) -- duplicate with 210
        set.met3[29] += " (-)" // (Museum) -- duplicate with 100 in all languages besides English
        set.met3[30] += " (-)" // Académie Étoile (30030) -- duplicate with 76
        set.met3[31] += " (-)" // Magenta Sector 2 (30031) -- duplicate with 59
        set.met3[32] += " (-)" // North Boulevard (30032) -- duplicate with 65
        set.met4[65] += " (-)" // Pokémon GO -- duplicate with 30012
        set.met4[70] += " (-)" // Pokémon HOME -- duplicate with 30018
        set.met6[05] += " (-)" // Lumiose City (6005) -- duplicate with 30026
        set.met3[33] += " (-)" // Rouge Sector 1 (30033) -- duplicate with 70
        set.met3[34] += " (-)" // Hyperspace Lumiose (30034) -- duplicate with 273
        set.met3[35] += " (-)" // Quasartico Inc. -- duplicate with 62

        deduplicate(&set.met0, group: 00000)
        deduplicate(&set.met3, group: 30000)
        deduplicate(&set.met4, group: 40000)
        deduplicate(&set.met6, group: 60000)
    }

    /// Appends duplicate count to strings in list.
    static func deduplicate(_ list: inout [String], group: Int) {
        var counts: [String: Int] = [:]

        for index in 0 ..< list.count {
            let key = list[index]

            if key.count == 0 {
                continue
            }

            let count = counts[key] ?? 0

            if count > 0 {
                list[index] += " (\(count + 1))"
                counts[key] = count + 1
            }
        }
    }
}
