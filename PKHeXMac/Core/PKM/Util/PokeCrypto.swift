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

    private static func shuffle<T>(data: inout Data, sv: UInt, blockSizeBytes: Int, ofType: T.Type) {
        guard sv != 0 else {
            return
        }

        let size = MemoryLayout<T>.size
        let count = blockSizeBytes / size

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

            swapBlocks(data: &data, a: index * blockSizeBytes, b: j * blockSizeBytes, count: count)

            // reflect permutation & update reverse map
            // no need to update processed indexes since they won't be used in future logs
            // we don't care to keep the full state of the perm, just location of unprocessed blocks
            let blockAtIndex = perm[index]
            perm[j] = blockAtIndex

            slotOf[blockAtIndex] = j
        }
    }

    private static func shuffle3(data: inout Data, sv: UInt) {
        shuffle(data: &data, sv: sv, blockSizeBytes: SIZE_3BLOCK, ofType: UInt.self)
    }

    private static func shuffle45(data: inout Data, sv: UInt) {
        shuffle(data: &data, sv: sv, blockSizeBytes: SIZE_4BLOCK, ofType: UInt64.self)
    }

    private static func shuffle67(data: inout Data, sv: UInt) {
        shuffle(data: &data, sv: sv, blockSizeBytes: SIZE_6BLOCK, ofType: UInt64.self)
    }

    private static func shuffle8(data: inout Data, sv: UInt) {
        shuffle(data: &data, sv: sv, blockSizeBytes: SIZE_8BLOCK, ofType: UInt64.self)
    }

    private static func shuffle8A(data: inout Data, sv: UInt) {
        shuffle(data: &data, sv: sv, blockSizeBytes: SIZE_8ABLOCK, ofType: UInt64.self)
    }

    /// Encrypts or decrypts the input `data` using the provided `seed`.
    /// For Gen 4/5 entities, this is the checksum for the main data, and the Personality Value for the party stats data.
    /// For Gen 6+ entities, the Personality value is used for both main data and party stats.
    private static func cryptArray(data: inout Data, seed: UInt) {
        data.withUnsafeMutableBytes { buffer in
            let uInt16s = buffer.bindMemory(to: UInt16.self)
            for i in uInt16s.indices {
                let finalSeed = (0x41c64e6d * seed) + 0x00006073

                uInt16s[i] ^= UInt16(finalSeed >> 16)
            }
        }
    }

    /// Specialized de/encryption method for Gen 3 entities, which use the XOR of `PID` and `OID` as a `seed`.
    private static func cryptArray3(data: inout Data, seed: UInt) {
        data.withUnsafeMutableBytes { buffer in
            let uInts = buffer.bindMemory(to: UInt.self)
            for i in uInts.indices {
                uInts[i] ^= seed
            }
        }
    }

    /// Decrypts an 80-byte format Gen 3 Pokemon byte array
    static func decrypt3(data: inout Data) {
        let pid = BinaryUtils.readUInt32LittleEndian(data)
        let oid = BinaryUtils.readUInt32LittleEndian(data[4...])

        let seed = pid ^ oid
        let sv = pid % 24

        let range = SIZE_3HEADER ..< SIZE_3STORED

        var shuffled = data[range]
        cryptArray3(data: &shuffled, seed: UInt(seed))
        shuffle3(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Encrypts an 80-byte format Gen 3 Pokemon byte array
    static func encrypt3(data: inout Data) {
        let pid = BinaryUtils.readUInt32LittleEndian(data)
        let oid = BinaryUtils.readUInt32LittleEndian(data[4...])

        let seed = pid ^ oid
        let sv = blockPositionInvert[Int(pid % 24)]

        let range = SIZE_3HEADER ..< SIZE_3STORED

        var shuffled = data[range]
        shuffle3(data: &shuffled, sv: UInt(sv))
        cryptArray3(data: &shuffled, seed: UInt(seed))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Decrypts a 136-byte array from Battle Revolution
    static func decrypt4BE(data: inout Data) {
        assert(data.count == SIZE_4STORED, "Data length must match Gen 4 stored size")

        let pv = BinaryUtils.readUInt32BigEndian(data)
        let sv = (pv >> 13) & 31

        let range = 8 ..< SIZE_4STORED

        var shuffled = data[range]
        shuffle45(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Encrypts a 136-byte array from Battle Revolution
    static func encrypt4BE(data: inout Data) {
        assert(data.count == SIZE_4STORED, "Data length must match Gen 4 stored size")

        let pv = BinaryUtils.readUInt32BigEndian(data)
        let sv = blockPositionInvert[Int((pv >> 13) & 31)]

        let range = 8 ..< SIZE_4STORED

        var shuffled = data[range]
        shuffle45(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Decrypts a 136-byte + party stat byte array
    static func decrypt45(data: inout Data) {
        assert([SIZE_4STORED, SIZE_4PARTY, SIZE_5STORED].contains(data.count), "Data length must match one of Gen 4 stored, Gen 4 party, or Gen 5 stored size")

        let pv = BinaryUtils.readUInt32LittleEndian(data)
        let checksum = BinaryUtils.readUInt32LittleEndian(data[6...])

        let sv = (pv >> 13) & 31

        let range = 8 ..< SIZE_4STORED

        var shuffled = data[range]
        cryptArray(data: &shuffled, seed: UInt(checksum))

        if data.count > SIZE_4STORED {
            let partyRange = SIZE_4STORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: UInt(pv))
            data.replaceSubrange(partyRange, with: party)
        }

        shuffle45(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Encrypts a 136-byte + party stat byte array
    static func encrypt45(data: inout Data) {
        assert([SIZE_4STORED, SIZE_4PARTY, SIZE_5STORED].contains(data.count), "Data length must match one of Gen 4 stored, Gen 4 party, or Gen 5 stored size")

        let pv = BinaryUtils.readUInt32LittleEndian(data)
        let checksum = BinaryUtils.readUInt32LittleEndian(data[6...])

        let sv = blockPositionInvert[Int((pv >> 13) & 31)]

        let range = 8 ..< SIZE_4STORED

        var shuffled = data[range]
        shuffle45(data: &shuffled, sv: UInt(sv))
        cryptArray(data: &shuffled, seed: UInt(checksum))

        if data.count > SIZE_4STORED {
            let partyRange = SIZE_4STORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: UInt(pv))
            data.replaceSubrange(partyRange, with: party)
        }

        data.replaceSubrange(range, with: shuffled)
    }

    /// Decrypts a 232-byte + party stat byte array
    static func decrypt67(data: inout Data) {
        assert([SIZE_6STORED, SIZE_6PARTY].contains(data.count), "Data length must match either Gen 6 stored or Gen 6 party size")

        let pv = UInt(BinaryUtils.readUInt32LittleEndian(data))
        let sv = (pv >> 13) & 31

        let range = 8 ..< SIZE_6STORED

        var shuffled = data[range]
        cryptArray(data: &shuffled, seed: pv)

        if data.count > SIZE_6STORED {
            let partyRange = SIZE_6STORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: pv)
            data.replaceSubrange(partyRange, with: party)
        }

        shuffle67(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Encrypts a 232-byte + party stat byte array
    static func encrypt67(data: inout Data) {
        assert([SIZE_6STORED, SIZE_6PARTY].contains(data.count), "Data length must match either Gen 6 stored or Gen 6 party size")

        let pv = UInt(BinaryUtils.readUInt32LittleEndian(data))
        let sv = blockPositionInvert[Int((pv >> 13) & 31)]

        let range = 8 ..< SIZE_6STORED

        var shuffled = data[range]
        shuffle67(data: &shuffled, sv: UInt(sv))
        cryptArray(data: &shuffled, seed: pv)

        if data.count > SIZE_6STORED {
            let partyRange = SIZE_6STORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: pv)
            data.replaceSubrange(partyRange, with: party)
        }

        data.replaceSubrange(range, with: shuffled)
    }

    /// Decrypts a Gen 8 PKM byte array
    static func decrypt8(data: inout Data) {
        assert([SIZE_8STORED, SIZE_8PARTY].contains(data.count), "Data length must match either Gen 8 stored or Gen 8 party size")

        let pv = UInt(BinaryUtils.readUInt32LittleEndian(data))
        let sv = (pv >> 13) & 31

        let range = 8 ..< SIZE_8STORED

        var shuffled = data[range]
        cryptArray(data: &shuffled, seed: pv)

        if data.count > SIZE_8STORED {
            let partyRange = SIZE_8STORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: pv)
            data.replaceSubrange(partyRange, with: party)
        }

        shuffle8(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Encrypts a Gen 8 PKM byte array
    static func encrypt8(data: inout Data) {
        assert([SIZE_8STORED, SIZE_8PARTY].contains(data.count), "Data length must match either Gen 8 stored or Gen 8 party size")

        let pv = UInt(BinaryUtils.readUInt32LittleEndian(data))
        let sv = blockPositionInvert[Int((pv >> 13) & 31)]

        let range = 8 ..< SIZE_8STORED

        var shuffled = data[range]
        shuffle8(data: &shuffled, sv: UInt(sv))
        cryptArray(data: &shuffled, seed: pv)

        if data.count > SIZE_8STORED {
            let partyRange = SIZE_8STORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: pv)
            data.replaceSubrange(partyRange, with: party)
        }

        data.replaceSubrange(range, with: shuffled)
    }

    /// Decrypts a Gen 8A PKM byte array
    static func decrypt8A(data: inout Data) {
        assert([SIZE_8ASTORED, SIZE_8APARTY].contains(data.count), "Data length must match either Gen 8A stored or Gen 8A party size")

        let pv = UInt(BinaryUtils.readUInt32LittleEndian(data))
        let sv = (pv >> 13) & 31

        let range = 8 ..< SIZE_8ASTORED

        var shuffled = data[range]
        cryptArray(data: &shuffled, seed: pv)

        if data.count > SIZE_8ASTORED {
            let partyRange = SIZE_8ASTORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: pv)
            data.replaceSubrange(partyRange, with: party)
        }

        shuffle8(data: &shuffled, sv: UInt(sv))

        data.replaceSubrange(range, with: shuffled)
    }

    /// Encrypts a Gen 8A PKM byte array
    static func encrypt8A(data: inout Data) {
        assert([SIZE_8ASTORED, SIZE_8APARTY].contains(data.count), "Data length must match either Gen 8A stored or Gen 8A party size")

        let pv = UInt(BinaryUtils.readUInt32LittleEndian(data))
        let sv = blockPositionInvert[Int((pv >> 13) & 31)]

        let range = 8 ..< SIZE_8ASTORED

        var shuffled = data[range]
        shuffle8(data: &shuffled, sv: UInt(sv))
        cryptArray(data: &shuffled, seed: pv)

        if data.count > SIZE_8ASTORED {
            let partyRange = SIZE_8ASTORED...
            var party = data[partyRange]

            cryptArray(data: &party, seed: pv)
            data.replaceSubrange(partyRange, with: party)
        }

        data.replaceSubrange(range, with: shuffled)
    }
}
