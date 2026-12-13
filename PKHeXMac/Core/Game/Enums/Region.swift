//
//  Region3DSIndex.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/6/24.
//

import Foundation

enum GCRegion: Int {
    case noRegion = 0, NTSC_J = 1, NTSC_U = 2, PAL = 3
}

/// 3DS Console Region Identifiers used for Generation 6 & 7 Mystery Gifts
enum Region3DSIndex: Int, CaseIterable, Comparable {
    case none = 0,
         japan = 1,
         northAmerica = 2,
         europe = 3,
         china = 4,
         korea = 5,
         taiwan = 6

    static func < (lhs: Region3DSIndex, rhs: Region3DSIndex) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}
