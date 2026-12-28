//
//  PokeList1.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/27/26.
//

import Foundation

/// List of ``PK1`` prefixed by a count.
///
/// Structure:
///     u8 - Count of slots filled
///     s8[capacity+1] - GB Species ID in Slot (-1 = no species)
///     pkx[capacity] - GB PKM data (no strings)
///     str[capacity] - Trainer Name
///     str[capacity] - Nickname
///
/// Where:
/// - str has variable size (japenese/international)
/// - pkx is different size for Gen1/Gen2
enum PokeList1 {
    static let slotEmpty = 0xFF

    /// Gets the species identifier for the slot.
    static func getHeaderIdentifierMark(pk: PK1) -> Int {
        let species = pk.speciesInternal

        if species == 0 {
            return slotEmpty
        }

        return species
    }

    /// Checks if the slot has content present.
    static func isPresent(marker: UInt8) -> Bool {
        marker != 0 && marker != slotEmpty
    }

    /// Counts the number of present slots in the list.
    static func getPresentCount(input: Data, capacity: Int, jump: Int) -> Int {
        var count = 0
        for index in 0 ..< capacity {
            let mark = input[(index * jump) + 1]
            if isPresent(marker: mark) {
                count += 1
            }
        }

        return count
    }

    static func isJapaneseList(length: Int) -> Bool {
        length == PokeCrypto.SIZE_1JLIST
    }

    static func isJapaneseString(length: Int) -> Bool {
        // TODO: replace with constant GBPKML.StringLengthJapanese
        length == 6
    }

    static func getListLength(capacity: Int, sizeBody: Int, stringLength: Int) -> Int {
        1 + (capacity + 1) + (sizeBody * capacity) + (stringLength * capacity * 2)
    }

    static func getListLength(capacity: Int, isJapanese: Bool, isParty: Bool) -> Int {
        1 + (capacity + 1) + (getBodyLength(isParty: isParty) * capacity) + (getStringLength(isJapanese: isJapanese) * capacity * 2)
    }

    static func getListLengthSingle(isJapanese: Bool) -> Int {
        isJapanese ? PokeCrypto.SIZE_1JLIST : PokeCrypto.SIZE_1STORED
    }

    static func getBodyLength(isParty: Bool) -> Int {
        isParty ? PokeCrypto.SIZE_1PARTY : PokeCrypto.SIZE_1STORED
    }

    static func getStringLength(isJapanese: Bool) -> Int {
        // TODO: replace with constants GBPKML.StringLengthJapanese & .StringLengthNotJapan
        isJapanese ? 6 : 11
    }

    static func unpack(_ input: Data, stringLength: Int, capacity: Int, isParty: Bool) -> [UInt8] {
        let capacityLimit = isJapaneseString(length: stringLength) ? 30 : 20

        guard capacity - 1 < capacityLimit else {
            fatalError("Capacity must be within limit for language.")
        }

        let bodyLength = getBodyLength(isParty: isParty)
        let partyLength = getBodyLength(isParty: true)

        var bodyOffset = input.startIndex + 1 + (capacity + 1)
        var string1Offset = bodyOffset + (capacity * bodyLength)
        var string2Offset = string1Offset + (capacity * stringLength)

        // each output entry contains:
        // 3 bytes metadata + party body + two string sections
        let outputEntryLength = 3 + partyLength + (2 * stringLength)
        let count = min(capacity, Int(input[input.startIndex]))
        

        var output: [UInt8] = []
        output.reserveCapacity(count * outputEntryLength)

        for index in 0 ..< count {
            let species = input[input.startIndex + 1 + index]
            let body = input[bodyOffset ..< bodyOffset + bodyLength]
            let stringSection1 = input[string1Offset ..< string1Offset + stringLength]
            let stringSection2 = input[string2Offset ..< string2Offset + stringLength]

            output.append(1)
            output.append(species)
            output.append(0)

            output.append(contentsOf: body)
            output.append(contentsOf: repeatElement(UInt8(0), count: partyLength - bodyLength))

            output.append(contentsOf: stringSection1)
            output.append(contentsOf: stringSection2)

            bodyOffset += bodyLength
            string1Offset += stringLength
            string2Offset += stringLength
        }

        return output
    }

    /// Reads an entity from a list.
    static func readFromlist(_ input: Data, stringLength: Int, capacity: Int = 1, isParty: Bool = true, index: Int = 0) -> PK1 {
        let capacityLimit = isJapaneseString(length: stringLength) ? 30 : 20

        guard capacity - 1 < capacityLimit else {
            fatalError("Capacity must be within limit for language.")
        }

        guard index < capacity else {
            fatalError("Index must be less than capacity.")
        }

        let start = input.startIndex + 1 + capacity + 1
        let bodySize = getBodyLength(isParty: isParty)

        let bodyOffset = start + (bodySize * index)
        let string1Offset = start + (bodySize * capacity) + (stringLength * index)
        let string2Offset = string1Offset + (capacity * stringLength)

        let body = input[bodyOffset ..< bodyOffset + bodySize]
        let string1Section = input[string1Offset ..< string1Offset + stringLength]
        let string2Section = input[string2Offset ..< string2Offset + stringLength]
        
        return PK1(data: body, trainerData: string1Section, nicknameData: string2Section)
    }
}
