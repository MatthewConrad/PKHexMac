//
//  PokeCrypto.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/29/26.
//

import Foundation

/// Logic related to encrypting and decrypting Pokemon entity data
enum PokeCrypto {
    private static let blockCount = 4

    static let SIZE_1ULIST = 69
    static let SIZE_1JLIST = 59
    static let SIZE_1PARTY = 44
    static let SIZE_1STORED = 33

    static let SIZE_2ULIST = 73
    static let SIZE_2JLIST = 63
    static let SIZE_2PARTY = 48
    static let SIZE_2STORED = 32
    static let SIZE_2STADIUM = 60

    static let SIZE_3CSTORED = 312
    static let SIZE_3XSTORED = 196
    static let SIZE_3PARTY = 100
    static let SIZE_3STORED = 80
    private static let SIZE_3HEADER = 32
    private static let SIZE_3BLOCK = 12

    static let SIZE_4PARTY = 236
    static let SIZE_4STORED = 136
    static let SIZE_4RSTORED = 164 // 4STORED + 0x1C bytes of extra data
    static let SIZE_4BPARTY = 220 // 4STORED + 0x54 bytes of extra data; conveniently same as Gen5 party.
    private static let SIZE_4BLOCK = 32

    static let SIZE_5PARTY = 220
    static let SIZE_5STORED = 136
    // static let SIZE_5BLOCK = SIZE_4BLOCK;

    static let SIZE_6PARTY = 0x104
    static let SIZE_6STORED = 0xe8
    static let SIZE_6BLOCK = 56

    // Gen7 Format is the same size as Gen6.
    static let SIZE_7PARTY = SIZE_6PARTY
    static let SIZE_7STORED = SIZE_6STORED
    static let SIZE_7BLOCK = SIZE_6BLOCK

    static let SIZE_8STORED = 8 + (blockCount * SIZE_8BLOCK) // 0x148
    static let SIZE_8PARTY = SIZE_8STORED + 0x10 // 0x158
    private static let SIZE_8BLOCK = 80 // 0x50

    static let SIZE_8ASTORED = 8 + (blockCount * SIZE_8ABLOCK) // 0x168
    static let SIZE_8APARTY = SIZE_8ASTORED + 0x10 // 0x178
    private static let SIZE_8ABLOCK = 88 // 0x58

    /// Positions for shuffling
    private static let blockPosition: [UInt8] = [
        0, 1, 2, 3, 0, 1, 3, 2, 0, 2, 1, 3, 0, 3, 1, 2,
        0, 2, 3, 1, 0, 3, 2, 1, 1, 0, 2, 3, 1, 0, 3, 2,
        2, 0, 1, 3, 3, 0, 1, 2, 2, 0, 3, 1, 3, 0, 2, 1,
        1, 2, 0, 3, 1, 3, 0, 2, 2, 1, 0, 3, 3, 1, 0, 2,
        2, 3, 0, 1, 3, 2, 0, 1, 1, 2, 3, 0, 1, 3, 2, 0,
        2, 1, 3, 0, 3, 1, 2, 0, 2, 3, 1, 0, 3, 2, 1, 0,

        // duplicates of 0-7 to eliminate modulus (32 => 24)
        0, 1, 2, 3, 0, 1, 3, 2, 0, 2, 1, 3, 0, 3, 1, 2,
        0, 2, 3, 1, 0, 3, 2, 1, 1, 0, 2, 3, 1, 0, 3, 2,
    ]

    private static let blockPositionInvert: [UInt8] = [
        00, 01, 02, 04,
        03, 05, 06, 07,
        12, 18, 13, 19,
        08, 10, 14, 20,
        16, 22, 09, 11,
        15, 21, 17, 23,

        // duplicates of 0-7 to eliminate modulus (32 => 24)
        00, 01, 02, 04,
        03, 05, 06, 07,
    ]

    private static func swapBlocks(data: inout Data, a: Int, b: Int, count: Int) {
        for index in 0 ..< count {
            data.swapAt(a + index, b + index)
        }
    }

    private static func shuffle(data: inout Data, sv: UInt, blockSizeBytes: Int) {
        guard sv != 0 else {
            return
        }

        var perm = Array(0 ..< blockCount)
        var slotOf = Array(0 ..< blockCount)

        let shuffleStart = Int(sv) * blockCount
        let shuffleCount = blockCount - 1

        for index in 0 ..< shuffleCount {
            let desired = Int(blockPosition[shuffleStart + index])

            let j = slotOf[desired]

            if j == 1 {
                continue
            }

            swapBlocks(data: &data, a: index * blockSizeBytes, b: j * blockSizeBytes, count: blockSizeBytes)

            // reflect permutation & update reverse map
            // no need to update processed indexes since they won't be used in future logs
            // we don't care to keep the full state of the perm, just location of unprocessed blocks
            let blockAtIndex = perm[index]
            perm[j] = blockAtIndex

            slotOf[blockAtIndex] = j
        }
    }

//    private static func decrypt3(data: Data) -> Data {
//        let pid = BinaryUtils.readUInt32LittleEndian(data)
//        let oid = BinaryUtils.readUInt32LittleEndian(data[4...])
//
//        let seed = pid ^ oid
//        let sv = pid % 24
//
//        let shuffle = data[SIZE_3HEADER ..< SIZE_3STORED]
//        return shuffle
//    }
}
