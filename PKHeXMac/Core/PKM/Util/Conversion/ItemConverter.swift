//
//  ItemConverter.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/28/26.
//

import Foundation

/// Logic for converting Item IDs between generation-specific value sets.
enum ItemConverter {
    /// Checks if the item can be kept during conversion from Gen 3 -> 4.
    static func isItemTransferable3to4(_ item: Int) -> Bool {
        item != NaN && item > 0
    }

    /// Converts a Gen 3 Item ID to Gen 4+ Item ID
    static func getItemFuture3(_ item: Int) -> Int {
        item >= item3to4.count ? NaN : item3to4[item]
    }

    /// Converts a Gen 2 Item ID to Gen 4+ Item ID.
    static func getItemFuture2(_ item: Int) -> Int {
        item >= item2to4.count ? NaN : item2to4[item]
    }

    /// Converts a Gen 4+ Item ID to Gen 3 Item ID.
    static func getItemOld3(_ item: Int) -> Int {
        if item == NaN {
            return 0
        }

        return item3to4.firstIndex(of: item) ?? 0
    }

    /// Converts a Gen 4+ Item ID to Gen 2 Item ID.
    static func getItemOld2(_ item: Int) -> Int {
        if item == NaN {
            return 0
        }

        return item2to4.firstIndex(of: item) ?? 0
    }

    /// Converts a Gen 1 Item ID to a Gen 2 Item ID.
    static func getItemFuture1(_ item: Int) -> Int {
        if !isCatchRateHeldItem(rate: item) {
            return getTeruSamaItem(item)
        }

        return item
    }

    /// Converts a Gen 1 "Teru-sama" Item ID to Gen 2 Item ID.
    static func getTeruSamaItem(_ item: Int) -> Int {
        switch item {
        case 0x19:
            return 0x92
        case 0x2D:
            return 0x53
        case 0x32:
            return 0xAE
        case 0x5A, 0x64, 0x78, 0x87, 0xBE, 0xC3, 0xDC, 0xFA, 0xFF:
            return 0xAD
        default:
            return item
        }
    }

    /// Gets a format-specific ``PKMProtocol.heldItem`` value depending on the desired format and the provided item's origin format.
    static func getItemForFormat(_ item: Int, origin: EntityContext, destination: EntityContext) -> Int {
        if item <= 0 {
            return 0
        }

        if origin == destination {
            return item
        }

        var adjustedItem = item
        if origin <= .gen3 {
            if destination > .gen3 {
                return origin == .gen2 ? getItemFuture2(adjustedItem) : getItemFuture3(adjustedItem)
            }

            if destination > origin {
                return 0 // can't set past-gen items
            }

            // ShowdownSet checks Gen 3 then Gen 2; for any Gen 2 collisions, remap 3->4->2
            adjustedItem = getItemOld2(getItemFuture3(adjustedItem))
            if adjustedItem <= 0 {
                return 0
            }
        }

        return switch destination {
        case .gen1:
            0
        case .gen2:
            getItemOld2(adjustedItem)
        case .gen3:
            getItemOld3(adjustedItem)
        default:
            adjustedItem
        }
    }

    static func isItemHM1(_ item: Int) -> Bool {
        item >= 196 && item <= 200
    }

    static func isItemHM2(_ item: Int) -> Bool {
        item >= 243 && item <= 249
    }

    static func isItemHM3(_ item: Int) -> Bool {
        item >= 339 && item <= 346
    }

    static func isItemHM4(_ item: Int) -> Bool {
        (item >= 420 && item <= 427) || item == 737
    }

    /// Gets the ``EntityContext.gen9a`` TM index from the old sequential TM index.
    static func getTechnicalMachineIndex9a(oldTM: Int) -> Int {
        if oldTM >= remapTechnicalMachineItemName9a.count {
            return oldTM
        }

        return oldTM + remapTechnicalMachineItemName9a[oldTM]
    }

    /// Checks if the catch rate value is equivalent to a Gen 2 held item.
    static func isCatchRateHeldItem(rate: Int) -> Bool {
        FlagUtil.getFlag(data: Data(catchRateIsHeldItem), bitIndex: rate)
    }

    // MARK: Mapping Tables and related constants

    /// Unused item ID, placeholder for item/sprite finding in Gens 2-4.
    private static let NaN: Int = 128

    /// Gen 2 items (index) and their corresponding Gen 4 item ID (value).
    private static let item2to4 = [
        000, 001, 002, 213, 003, 004, NaN, 450, 081, 018, // 0
        019, 020, 021, 022, 023, 024, 025, 026, 017, 078, // 1
        079, 041, 082, 083, 084, NaN, 045, 046, 047, 048, // 2
        256, 049, 050, 060, 085, 257, 092, 063, 027, 028, // 3
        029, 055, 076, 077, 056, NaN, 030, 031, 032, 057, // 4
        NaN, 058, 059, 061, 444, NaN, NaN, 216, 445, 446, // 5
        NaN, 447, 051, 038, 039, 040, 478, 464, 456, 484, // 6
        NaN, 482, 033, 217, 151, NaN, 237, 244, 149, 153, // 7
        152, 245, 221, 156, 150, 485, 086, 087, 222, 486, // 8
        NaN, 223, 487, 488, 224, 243, 248, 490, 241, 491, // 9
        NaN, 489, 240, 473, NaN, 259, 228, 246, 242, 157, // 10
        088, 089, 229, 247, 504, NaN, NaN, 239, 258, 230, // 11
        NaN, 034, 035, 036, 037, 238, 231, 475, 481, NaN, // 12
        NaN, 090, 091, 476, 480, NaN, NaN, NaN, 249, 043, // 13
        232, NaN, NaN, 233, 250, NaN, 234, NaN, NaN, NaN, // 14
        154, 235, NaN, NaN, NaN, NaN, 044, 495, NaN, 493, // 15
        NaN, 492, NaN, 236, 497, 498, 496, NaN, NaN, 080, // 16
        NaN, NaN, 252, 155, 158, 477, NaN, 500, 483, NaN, // 17
        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, // 18
        NaN, 328, 329, 330, 331, 331, 332, 333, 334, 335, // 19
        336, 337, 338, 339, 340, 341, 342, 343, 344, 345, // 20
        346, 347, 348, 349, 350, 351, 352, 353, 354, 355, // 21
        355, 356, 357, 358, 359, 360, 361, 362, 363, 364, // 22
        365, 366, 367, 368, 369, 370, 371, 372, 373, 374, // 23
        375, 376, 377, 420, 421, 422, 423, 424, 425, 426, // 24
        427, NaN, NaN, NaN, NaN, NaN,
    ]

    /// Gen 3 items (index) and their corresponding Gen 4 item ID (value).
    private static let item3to4 = [
        000, 001, 002, 003, 004, 005, 006, 007, 008, 009,
        010, 011, 012, 017, 018, 019, 020, 021, 022, 023,
        024, 025, 026, 027, 028, 029, 030, 031, 032, 033,
        034, 035, 036, 037, 038, 039, 040, 041, 042, 065,
        066, 067, 068, 069, 043, 044, 070, 071, 072, 073,
        074, 075, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, 045, 046, 047, 048, 049, 050, 051,
        052, 053, NaN, 055, 056, 057, 058, 059, 060, 061,
        063, 064, NaN, 076, 077, 078, 079, NaN, NaN, NaN,
        NaN, NaN, NaN, 080, 081, 082, 083, 084, 085, NaN,
        NaN, NaN, NaN, 086, 087, NaN, 088, 089, 090, 091,
        092, 093, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, 149, 150, 151, 152, 153, 154, 155,
        156, 157, 158, 159, 160, 161, 162, 163, 164, 165,
        166, 167, 168, 169, 170, 171, 172, 173, 174, 175,
        176, 177, 178, 179, 180, 181, 182, 183, 201, 202,
        203, 204, 205, 206, 207, 208, NaN, NaN, NaN, 213,
        214, 215, 216, 217, 218, 219, 220, 221, 222, 223,
        224, 225, 226, 227, 228, 229, 230, 231, 232, 233,
        234, 235, 236, 237, 238, 239, 240, 241, 242, 243,
        244, 245, 246, 247, 248, 249, 250, 251, 252, 253,
        254, 255, 256, 257, 258, 259, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, NaN, 260, 261, 262, 263, 264,

        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
        328, 329, 330, 331, 332, 333, 334, 335, 336, 337,
        338, 339, 340, 341, 342, 343, 344, 345, 346, 347,
        348, 349, 350, 351, 352, 353, 354, 355, 356, 357,
        358, 359, 360, 361, 362, 363, 364, 365, 366, 367,
        368, 369, 370, 371, 372, 373, 374, 375, 376, 377,
    ]

    private static let catchRateIsHeldItem: [UInt8] = [
        0x3F, 0xFF, 0xFF, 0xFD, 0xFF, 0xDF, 0x3B, 0xD2,
        0x03, 0xFF, 0xFF, 0xFB, 0xEF, 0xFF, 0xE7, 0x7E,
        0x18, 0x9C, 0xC5, 0xF1, 0xFB, 0x77, 0xF0, 0xBF,
        0xF7, 0xFF, 0xFF, 0xEF, 0xFF, 0xFF, 0x07, 0x00,
    ]

    /// Old (sequential) index to Legends: ZA "scrambled" order that is displayed to user.
    private static let remapTechnicalMachineItemName9a = [
        0, 0, 0, 0, +02, 0, +01, +22, +03, 0,
        +13, +35, +30, +11, +91, +29, 0, 0, +29, +40,
        +31, -02, +42, +70, +43, +81, +43, -02, 0, +34,
        +44, -21, 0, -02, -14, -02, +17, +11, 0, -03,
        -18, +57, -03, -03, -31, +13, -03, +28, -03, +55,
        0, +22, +50, -27, -05, +52, -04, +22, -04, -25,
        -04, -04, 0, -22, -04, -04, +12, +29, -13, +12,
        -43, -06, -06, -65, -06, -45, -06, -06, -06, +22,
        -68, +06, -68, -07, -07, -64, -71, -07, +15, -07,
        -07, -07, -07, -07, -90, -07, -07, -07, -80, -07,
        -63, 0, -08, -08, -13, -08, -71, -08, -08,
        0,
        +01, +02, +02, +03, +04, +06, +06, +06, +07, +08,
        +09, +12, +12, +13, +15, +17, +17, +29, +29, -21,
        -20, -19, -17, -16, -15, -15, -12, -11, -10, -09,
        -09, -09, -07, -06, -06, -05, -05, -03, -03, -03,
        -03, -03, -03, -03, -03, -03, -03, -03, -03, -01,
        -01, -01,
    ]
}
