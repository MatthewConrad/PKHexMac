//
//  LocationSet4.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/11/24.
//

import Foundation

/// Gen 4-specific met location name holder.
/// - remark: Multi-segment, small gaps
struct LocationSet4: LocationSet {
    var met0: [String] = []
    var met2: [String] = []
    var met3: [String] = []

    func GetLocationNames(bankId: Int) -> [String] {
        switch bankId {
        case 0:
            return met0
        case 2:
            return met2
        case 3:
            return met3
        default:
            return []
        }
    }

    func Get(names: [String], index: Int) -> String {
        return if index >= names.count {
            ""
        } else {
            names[index]
        }
    }

    func GetLocationName(locationId: Int) -> String {
        return if locationId >= 3000 {
            Get(names: met3, index: locationId-3000)
        } else if locationId >= 2000 {
            Get(names: met2, index: locationId-2000)
        } else {
            Get(names: met0, index: locationId)
        }
    }

    func GetAll() -> [Int: [String]] {
        return [0: met0, 2: met2, 3: met3]
    }
}
