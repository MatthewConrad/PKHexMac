//
//  PokeblockFlavor.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/3/24.
//

import Foundation

enum PokeblockFlavor: Int {
    case spicy = 0,
         sour,
         sweet,
         dry,
         bitter

    private static let flavors = 5

    /// Initializes a PokeblockFlavor from a raw int value, re-mapping out-of-bounds values to ``spicy``
    init(fromInt: Int) {
        self = PokeblockFlavor(rawValue: fromInt) ?? .spicy
    }

    static func getLikedBlockFlavor(nature: Nature) -> PokeblockFlavor {
        PokeblockFlavor(fromInt: nature.rawValue / flavors)
    }
    static func getDislikedBlockFlavor(nature: Nature) -> PokeblockFlavor {
        PokeblockFlavor(fromInt: nature.rawValue % flavors)
    }
}
