//
//  Awakened.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/4/24.
//

import Foundation

/// Exposes information about the stat boots gained when Awakened
/// - remark: used only in LGP/E. Formerly `IAwakened`
protocol Awakenable {
    var avHP: Int { get set }
    var avATK: Int { get set }
    var avDEF: Int { get set }
    var avSPA: Int { get set }
    var avSPD: Int { get set }
    var avSPE: Int { get set }
}

extension Awakenable {
    var awakeningMax: Int { 200 }

    func getAVs() -> [Int] {
        [avHP, avATK, avDEF, avSPA, avSPD, avSPE]
    }

    func getAV(index: Int) -> Int {
        let all = getAVs()

        return if (0 ... all.count).contains(index) {
            all[index]
        } else {
            0
        }
    }

    mutating func setAVs(values: [Int]) {
        avHP = values[0]
        avATK = values[1]
        avDEF = values[2]
        avSPA = values[3]
        avSPD = values[4]
        avSPE = values[5]
    }

    mutating func setAV(index: Int, value: Int) {
        switch index {
        case 0:
            avHP = value
        case 1:
            avATK = value
        case 2:
            avDEF = value
        case 3:
            avSPA = value
        case 4:
            avSPD = value
        case 5:
            avSPE = value
        default:
            return
        }
    }

    mutating func awakeningSetAllTo(value: Int) {
        avHP = value
        avATK = value
        avDEF = value
        avSPE = value
        avSPA = value
        avSPD = value
    }

    mutating func awakeningClear() {
        awakeningSetAllTo(value: 0)
    }

    mutating func awakeningMaximize() {
        awakeningSetAllTo(value: awakeningMax)
    }

    func awakeningSum() -> Int {
        Int(avHP + avATK + avDEF + avSPE + avSPA + avSPD)
    }

    func isAwakeningAboveOrEqual(initial: Awakenable) -> Bool {
        let all = getAVs(),
            initialAll = initial.getAVs()

        for index in 0 ..< all.count {
            if all[index] < initialAll[index] {
                return false
            }
        }

        return true
    }

    func isAwakeningBelow(initial: Awakenable) -> Bool {
        !isAwakeningAboveOrEqual(initial: initial)
    }

    // TODO: finish me after PB7
}
