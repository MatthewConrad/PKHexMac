//
//  LocationSet6.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/11/24.
//

import Foundation

/// Generation 5+ specific met location name holder
/// - remark: Multi-segment, large gaps
struct LocationSet6: LocationSet {
    var met0: [String] = []
    var met3: [String] = []
    var met4: [String] = []
    var met6: [String] = []

    func GetLocationNames(bankId: Int) -> [String] {
        switch bankId {
        case 0:
            return met0
        case 3:
            return met3
        case 4:
            return met4
        case 6:
            return met6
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
        return if locationId >= 60000 {
            Get(names: met6, index: locationId-60000)
        } else if locationId >= 40000 {
            Get(names: met4, index: locationId-40000)
        } else if locationId >= 30000 {
            Get(names: met3, index: locationId-30000)
        } else {
            Get(names: met0, index: locationId)
        }
    }

    func GetAll() -> [Int: [String]] {
        return [0: met0, 3: met3, 4: met4, 6: met6]
    }
}
