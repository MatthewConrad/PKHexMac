//
//  SAV1Offsets.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/29/26.
//

import Foundation

struct Sav1Offsets {
    let OT: Int = 0x2598
    var dexCaught: Int
    var dexSeen: Int
    var items: Int
    var money: Int
    var rival: Int
    var options: Int
    var badges: Int
    var tid16: Int
    var pikaFriendship: Int
    var pikaBeachScore: Int
    var printerBrightness: Int
    var pcItems: Int
    var currentBoxIndex: Int
    var coin: Int
    var objectSpawnFlags: Int
    var starter: Int
    var eventFlag: Int
    var eventWork: Int
    var playTime: Int
    var daycare: Int
    var party: Int
    var currentBox: Int
    var checksum: Int
    var hallOfFameCount: Int

    static func getIntl() -> Sav1Offsets {
        Sav1Offsets(
            dexCaught: 0x25A3,
            dexSeen: 0x25B6,
            items: 0x25C9,
            money: 0x25F3,
            rival: 0x25F6,
            options: 0x2601,
            badges: 0x2602,
            tid16: 0x2605,
            pikaFriendship: 0x271C,
            pikaBeachScore: 0x2741,
            printerBrightness: 0x2744,
            pcItems: 0x27E6,
            currentBoxIndex: 0x284C,
            coin: 0x284E,
            objectSpawnFlags: 0x2850,
            starter: 0x2852,
            eventFlag: 0x289C,
            eventWork: 0x29C3,
            playTime: 0x29F3,
            daycare: 0x2CED,
            party: 0x2CF4,
            currentBox: 0x2F2C,
            checksum: 0x30C0,
            hallOfFameCount: 0x3523
        )
    }

    static func getJapanese() -> Sav1Offsets {
        Sav1Offsets(
            dexCaught: 0x259E,
            dexSeen: 0x25B1,
            items: 0x25C4,
            money: 0x25EE,
            rival: 0x25F1,
            options: 0x25F7,
            badges: 0x25F8,
            tid16: 0x25FB,
            pikaFriendship: 0x2712,
            pikaBeachScore: 0x2737,
            printerBrightness: 0x273A,
            pcItems: 0x27DC,
            currentBoxIndex: 0x2842,
            coin: 0x2844,
            objectSpawnFlags: 0x2846,
            starter: 0x2848, // 2 bytes after Coin
            eventFlag: 0x2892,
            eventWork: 0x29B9,
            playTime: 0x29E9,
            daycare: 0x2CA0,
            party: 0x2CA7,
            currentBox: 0x2ED5,
            checksum: 0x302D,
            hallOfFameCount: 0x3594
        )
    }
}
