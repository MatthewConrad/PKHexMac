//
//  FlagUtil.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

/// Utility logic for dealing with bitflags in a byte array.
enum FlagUtil {
    /// Gets the requested `bitIndex` from the byte at `offset`.
    static func getFlag(data: Data, offset: Int, bitIndex: Int) -> Bool {
        let guardedBitIndex = bitIndex & 7
        return (data[offset] >> guardedBitIndex & 1) != 0
    }

    static func getFlag(data: Data, bitIndex: Int) -> Bool {
        getFlag(data: data, offset: bitIndex >> 3, bitIndex: bitIndex)
    }

    /// Sets the requested `bitIndex` to the byte at `offset`
    static func setFlag(data: inout Data, offset: Int, bitIndex: Int, value: Bool) {
        let guardedBitIndex = bitIndex & 7

        let current = data[offset] & ~(1 << guardedBitIndex)
        let newValue = current | ((value ? 1 : 0) << guardedBitIndex)

        data[offset] = UInt8(newValue)
    }

    static func setFlag(data: inout Data, bitIndex: Int, value: Bool) {
        setFlag(data: &data, offset: bitIndex >> 3, bitIndex: bitIndex, value: value)
    }

    /// Gets a boolean array from a byte array, where value corresponds to a bit in the original byte array.
    static func getBitFlagArray(data: Data, count: Int) -> [Bool] {
        var result = Array(repeating: false, count: count)

        for index in 0 ..< count {
            let bit = data[index >> 3] & (1 << index & 7)

            result.insert(bit != 0, at: index)
        }

        return result
    }

    static func getBitFlagArray(data: Data) -> [Bool] {
        getBitFlagArray(data: data, count: data.count << 3)
    }

    /// Sest the bit flags in the specified byte array based on the provided boolean values.
    static func setBitFlagArray(data: inout Data, value: [Bool]) {
        for index in 0 ..< value.count {
            let offset = index >> 3
            let mask = 1 << (index & 7)

            if value[index] {
                data[offset] |= UInt8(mask)
            } else {
                data[offset] &= ~UInt8(mask)
            }
        }
    }
}
