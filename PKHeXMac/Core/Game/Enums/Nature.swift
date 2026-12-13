//
//  Nature.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/6/24.
//

import Foundation

/// Nature ID values for the corresponding English nature name.
enum Nature: Int, CaseIterable, Comparable {
    case hardy = 0,
         lonely = 1,
         brave = 2,
         adamant = 3,
         naughty = 4,
         bold = 5,
         docile = 6,
         relaxed = 7,
         impish = 8,
         lax = 9,
         timid = 10,
         hasty = 11,
         serious = 12,
         jolly = 13,
         naive = 14,
         modest = 15,
         mild = 16,
         quiet = 17,
         bashful = 18,
         rash = 19,
         calm = 20,
         gentle = 21,
         sassy = 22,
         careful = 23,
         quirky = 24,

         random = 25

    /// Initializes a Nature from a raw int value, re-mapping out-of-bounds values to `Nature.Random`
    init(fromInt: Int) {
        self = Nature(rawValue: fromInt) ?? .random
    }

    static func < (lhs: Nature, rhs: Nature) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    /// Checks if the Nature is a valid, not-Random Nature
    /// - returns: true if Nature is an actual nature
    func isFixed() -> Bool {
        return self < .random
    }

    /// Checks if the Nature has no stat amplifications
    /// - returns: true is the Nature does not influence stats
    func isNeutral() -> Bool {
        return self.isFixed() && self.rawValue % 6 == 0
    }

    /// Checks if the Nature is a mint nature
    /// - returns: true if the Nature can be set by a mint
    func isMint() -> Bool {
        return self.isFixed() && self.rawValue % 6 != 0 || self == .serious
    }
}
