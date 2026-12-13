//
//  CaughtData2.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/4/24.
//

import Foundation

/// Met data interface for details introduced by ``GameVersion/crystal`` in Gen 2
/// - remark: Formerly CaughtData2
protocol CatchableGen2 {
    var caughtData: UInt16 { get set }
    var metTimeOfDay: Int { get set }
    var metLevel: Int { get set }
    var originalTrainerGender: Int { get set }
    var metLocation: UInt16 { get set }
}
