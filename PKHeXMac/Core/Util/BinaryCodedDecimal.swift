//
//  BinaryCodedDecimal.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/21/26.
//

import Foundation

/// 4-bit decimal encoding used by some Gen 1 save file values
enum BinaryCodedDecimal {
    private static func pushDigit(to value: inout UInt32, _ digit: UInt8) {
        let cent = value * 100
        let decim = UInt32(10 * (digit >> 4))
        let byte = UInt32(digit & 0xf)

        value = cent + decim + byte
    }

    private static func getLowestTuple(of value: UInt32) -> UInt8 {
        UInt8((((value / 10) % 10) << 4) | (value % 10))
    }

    /// Returns a 32-bit unsigned integer converted from bytes in a Binary Coded Decimal format byte.
    static func readUInt32BigEndian(from data: Data) -> UInt32 {
        var result: UInt32 = 0

        for byte in data {
            pushDigit(to: &result, byte)
        }

        return result
    }

    /// Writes a 32-bit unsigned integer to the buffer.
    static func writeUInt32BigEndian(to data: inout Data, value: UInt32) {
        var toWrite = value

        for index in stride(from: data.count - 1, through: 0, by: -1) {
            data[index] = getLowestTuple(of: toWrite)

            toWrite = toWrite / 100
        }
    }

    /// Returns a 32-bit unsigned integer converted from bytes in a Binary Coded Decimal format byte.
    static func readUInt32LittleEndian(from data: Data) -> UInt32 {
        var result: UInt32 = 0

        for index in stride(from: data.count - 1, through: 0, by: -1) {
            pushDigit(to: &result, data[index])
        }

        return result
    }

    /// Writes a 32-bit unsigned integer to the buffer.
    static func writeUInt32LittleEndian(to data: inout Data, value: UInt32) {
        var toWrite = value

        for index in 0 ..< data.count {
            data[index] = getLowestTuple(of: toWrite)

            toWrite = toWrite / 100
        }
    }
}
