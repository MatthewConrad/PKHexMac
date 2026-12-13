//
//  TrainerID32.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

// 16-bit Trainer ID
protocol TrainerID16: TrainerID {
    var TID16: Int { get set }
}

// Object stores a numerical trainer ID
protocol TrainerID32: TrainerID16 {
    // 32-bit trainer ID (0-4,294,967,295)
    var ID32: UInt { get set }
    // 16-bit secret id (0-65535)
    var SID16: Int { get set }
}

extension TrainerID32 {
    func getTrainerTID7() -> UInt {
        return ID32 % 1000000
    }

    func getTrainerSID7() -> UInt {
        return ID32 / 1000000
    }

    mutating func setTrainerTID7(value: UInt) {
        ID32 = ((ID32 / 1000000) * 1000000) + value
    }

    mutating func setTrainerSID7(value: UInt) {
        ID32 = (value * 1000000) + (ID32 % 1000000)
    }

    mutating func setTrainerID16(tid16: UInt, sid16: UInt) {
        ID32 = (sid16 << 16) | tid16
    }

    mutating func setTrainerID7(tid7: UInt, sid7: UInt) {
        ID32 = (sid7 * 1000000) + tid7
    }

    func isValidTrainerID7(tid7: UInt, sid7: UInt) -> Bool {
        sid7 * 1000000 + tid7 <= UInt.max
    }

    func getDisplayTID() -> UInt {
        switch TrainerIDDisplayFormat {
            case .SixDigit: return getTrainerTID7()
            default: return UInt(TID16)
        }
    }

    func getDisplaySID() -> UInt {
        switch TrainerIDDisplayFormat {
            case .SixDigit: return getTrainerSID7()
            default: return UInt(SID16)
        }
    }

    mutating func setDisplayTID(value: UInt) {
        switch TrainerIDDisplayFormat {
            case .SixDigit: setTrainerTID7(value: value)
            default: TID16 = Int(value)
        }
    }

    mutating func setDisplaySID(value: UInt) {
        switch TrainerIDDisplayFormat {
            case .SixDigit: setTrainerSID7(value: value)
            default: SID16 = Int(value)
        }
    }

    mutating func setDisplayID(tid: UInt, sid: UInt) {
        switch TrainerIDDisplayFormat {
            case .SixDigit: setTrainerID7(tid7: tid, sid7: sid)
            default: setTrainerID16(tid16: tid, sid16: sid)
        }
    }

    func getShinyXor(pid: UInt) -> Int {
        let pidXor = pid>>16 ^ pid&0xFFFF
        return Int(pidXor) ^ SID16 ^ TID16
    }

    func isShiny(pid: UInt, gen: Int = 7) -> Bool {
        let pidXor = pid>>16 ^ pid&0xFFFF
        let xor = Int(pidXor) ^ SID16 ^ TID16

        let threshold = gen >= 7 ? 16 : 8

        return xor < threshold
    }
}
