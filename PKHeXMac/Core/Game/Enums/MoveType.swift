//
//  MoveType.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/6/24.
//

import Foundation

/// Elemental type a move has; additionally, types a PKM can have.
enum MoveType: Int, CaseIterable, Comparable {
    case anyMoveType = -1,
         normal = 0,
         fighting = 1,
         flying = 2,
         poison = 3,
         ground = 4,
         rock = 5,
         bug = 6,
         ghost = 7,
         steel = 8,
         fire = 9,
         water = 10,
         grass = 11,
         electric = 12,
         psychic = 13,
         ice = 14,
         dragon = 15,
         dark = 16,
         fairy = 17,

         /* Utility cases for Tera Types */
         overrideNone = 18,
         stellar = 99

    static func < (lhs: MoveType, rhs: MoveType) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    static func - (lhs: MoveType, rhs: Int) -> MoveType {
        let rawSubtract = lhs.rawValue - rhs
        return MoveType(rawValue: rawSubtract) ?? .anyMoveType
    }

    func getMoveTypeFromG12() -> MoveType {
        var type = self
        if type <= .rock {
            return type
        }

        type = type - 1
        if type <= .steel {
            return type
        }

        type = type - 10
        return type
    }

    func getMoveTypeForGeneration(generation: Int) -> MoveType {
        if generation <= 2 {
            return self.getMoveTypeFromG12()
        }

        return self
    }
}
