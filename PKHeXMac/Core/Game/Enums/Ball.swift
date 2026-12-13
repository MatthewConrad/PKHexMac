//
//  Ball.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/6/24.
//

import Foundation

/// Ball IDs for the corresponding English ball name.
enum Ball: Int, CaseIterable, Comparable {
    case none = 0,

         master = 1,
         ultra = 2,
         great = 3,
         poke = 4,

         safari = 5,

         net = 6,
         dive = 7,
         nest = 8,
         `repeat` = 9,
         timer = 10,
         luxury = 11,
         premier = 12,
         dusk = 13,
         heal = 14,
         quick = 15,

         cherish = 16,

         fast = 17,
         level = 18,
         lure = 19,
         heavy = 20,
         love = 21,
         friend = 22,
         moon = 23,

         sport = 24,
         dream = 25,
         beast = 26,

         // Legends: Arceus
         strange = 27,
         plaPoke = 28,
         plaGreat = 29,
         plaUltra = 30,
         plaFeather = 31,
         plaWing = 32,
         plaJet = 33,
         plaHeavy = 34,
         plaLeaden = 35,
         plaGigaton = 36,
         plaOrigin = 37

    static func < (lhs: Ball, rhs: Ball) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    func isApricornBall() -> Bool {
        return self >= .fast && self <= .moon
    }

    func isLegendBall() -> Bool {
        return self >= .plaPoke && self <= .plaOrigin
    }
}
