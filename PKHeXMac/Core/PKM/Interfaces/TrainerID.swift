//
//  TrainerID.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

enum TrainerIDFormat {
    case
        /// Don't use me!
        none,
        /// 16-bit Trainer ID. Gens 1 & 2 only, Secret didn't exist.
        sixteenBitSingle,
        /// 16-bit Trainer ID, 16-bit secret ID. Gens 3-6, and Gen 1-2 transfers in Gen 7+.
        sixteenBit,
        /// 32-bit Trainer ID, showing the lowest 6 digits. Gen 7+ origin.
        sixDigit
}

protocol TrainerID {
    var trainerIDDisplayFormat: TrainerIDFormat { get }
    var trainerIDFormatStringTID: String { get }
    var trainerIDFormatStringSID: String { get }
}

extension TrainerID {
    var tid7Format: String { "%06d" }
    var sid7Format: String { "%04d" }
    var tid16Format: String { "%05d" }
    var sid16Format: String { "%05d" }

    var trainerIDFormatStringTID: String {
        return if trainerIDDisplayFormat == TrainerIDFormat.sixDigit {
            tid7Format
        } else {
            tid16Format
        }
    }

    var trainerIDFormatStringSID: String {
        return if trainerIDDisplayFormat == TrainerIDFormat.sixDigit {
            sid7Format
        } else {
            sid16Format
        }
    }
}
