//
//  LocationSet0.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/11/24.
//

import Foundation

/// Gen 2-3 specific met location name holder
/// - remark: Single segment, no shift bias
struct LocationSet0: LocationSet {
    var met0: [String] = []

    func GetLocationNames(bankId: Int) -> [String] {
        switch bankId {
        case 0:
            return met0
        default:
            return []
        }
    }

    func GetLocationName(locationId: Int) -> String {
        return if locationId >= met0.count {
            ""
        } else {
            met0[locationId]
        }
    }

    func GetAll() -> [Int: [String]] {
        return [0: met0]
    }
}
