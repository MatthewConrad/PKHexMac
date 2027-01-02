//
//  TrainerID32.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

/// Stores a 16-bit Trainer ID.
protocol TrainerID16Readable: TrainerID {
    var TID16: Int { get }
}

/// Stores a 16-bit Trainer ID
protocol TrainerID16: TrainerID16Readable {
    var TID16: Int { get set }
}

/// Stores a 32-bit Trainer ID
protocol TrainerID32Readable: TrainerID16Readable {
    var ID32: Int { get }

    var SID16: Int { get }
}

/// Stores a 32-bit Trainer ID
protocol TrainerID32: TrainerID32Readable, TrainerID16 {
    /// 32-bit trainer ID (0-4,294,967,295)
    var ID32: Int { get set }
    /// 16-bit secret id (0-65535)
    var SID16: Int { get set }
}

extension TrainerID32Readable {
    /// The correct ``TrainerIdFormat`` to use for the ``TrainerID32Readable``.
    var trainerIDFormat: TrainerIDFormat {
        switch self {
            case let pk as PKMProtocol where pk.format <= 2:
                .sixteenBitSingle
            case let pk as PKMProtocol where pk.version == .anyGame:
                pk.format >= 7 ? .sixDigit : .sixteenBit
            case let sv as Generational:
                sv.generation >= 7 ? .sixDigit : .sixteenBit
            default:
                .sixteenBit
        }
    }
}

extension TrainerID32 {
    var trainerTID7: Int {
        get {
            ID32 % 1000000
        }
        set {
            ID32 = ((ID32 / 1000000) * 1000000) + newValue
        }
    }

    var trainerSID7: Int {
        get {
            ID32 / 1000000
        }
        set {
            ID32 = (newValue * 1000000) + (ID32 % 1000000)
        }
    }

    var displayTID: Int {
        get {
            switch trainerIDDisplayFormat {
                case .sixDigit: return self.trainerTID7
                default: return TID16
            }
        }
        set {
            switch trainerIDDisplayFormat {
                case .sixDigit: self.trainerTID7 = newValue
                default: TID16 = newValue
            }
        }
    }

    var displaySID: Int {
        get {
            switch trainerIDDisplayFormat {
                case .sixDigit: return self.trainerSID7
                default: return SID16
            }
        }
        set {
            switch trainerIDDisplayFormat {
                case .sixDigit: self.trainerSID7 = newValue
                default: SID16 = newValue
            }
        }
    }

    mutating func setTrainerID16(tid16: Int, sid16: Int) {
        ID32 = (sid16 << 16) | tid16
    }

    mutating func setTrainerID7(tid7: Int, sid7: Int) {
        ID32 = (sid7 * 1000000) + tid7
    }

    func isValidTrainerID7(tid7: Int, sid7: Int) -> Bool {
        sid7 * 1000000 + tid7 <= UInt.max
    }

    mutating func setDisplayID(tid: Int, sid: Int) {
        switch trainerIDDisplayFormat {
            case .sixDigit: self.setTrainerID7(tid7: tid, sid7: sid)
            default: self.setTrainerID16(tid16: tid, sid16: sid)
        }
    }

    func getShinyXor(pid: Int) -> Int {
        let pidXor = pid >> 16 ^ pid&0xFFFF
        return pidXor ^ SID16 ^ TID16
    }

    func isShiny(pid: Int, gen: Int = 7) -> Bool {
        let pidXor = pid >> 16 ^ pid&0xFFFF
        let xor = Int(pidXor) ^ SID16 ^ TID16

        let threshold = gen >= 7 ? 16 : 8

        return xor < threshold
    }

    func getTextRepresentation() -> String {
        if self.trainerIDDisplayFormat != .sixteenBit {
            let tid = String(format: self.tid16Format, self.TID16)
            let sid = String(format: self.sid16Format, self.SID16)
            return "ID: \(tid)/\(sid)"
        }

        let mask = 1000000
        let tid7 = String(format: self.tid7Format, self.ID32 % mask)
        let sid7 = String(format: self.sid7Format, self.ID32 / mask)
        return "ID: \(sid7)/\(tid7)"
    }

    func getTSV(generation: Int) -> Int {
        if trainerIDDisplayFormat == .none {
            return Int(UInt.max)
        }

        let xor = SID16 ^ TID16
        if generation <= 5 {
            return xor >> 3
        }

        return xor >> 4
    }
}
