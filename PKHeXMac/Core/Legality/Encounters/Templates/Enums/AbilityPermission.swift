//
//  AbilityPermission.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 4/14/24.
//

import Foundation

/// ``PKMProtocol/ability`` legality permissions.
enum AbilityPermission: Int {
    case any12H = -1,
         any12 = 0,
         onlyFirst = 1,
         onlySecond = 2,
         onlyHidden = 4

    /// Returns the value for the given index.
    func getSingleValue() -> Int {
        switch self {
        case .onlyFirst:
            return 0
        case .onlySecond:
            return 1
        case .onlyHidden:
            return 2
        default:
            fatalError("Invalid value: \(self)")
        }
    }

    /// Returns the Ability Permission value for the given index.
    func isSingleValue() -> (index: Int, success: Bool) {
        switch self {
        case .onlyFirst:
            return (0, true)
        case .onlySecond:
            return (1, true)
        case .onlyHidden:
            return (2, true)
        default:
            return (0, false)
        }
    }

    /// Indicates if the given AbilityPermission can be initially obtained with a hidden ability.
    func canBeHidden() -> Bool {
        switch self {
        case .any12H, .onlyHidden:
            return true
        default:
            return false
        }
    }
}

/// Represents the legality of hidden abilities in encounters.
/// - remark: Only used for Encounter Slots to help indicate if the type of slot can possible originate with a hidden ability.
enum HiddenAbilityPermission: Int {
    case
        /// Never originates with a hidden ability
        /// - remark: Default, since coercing a hidden ability to appear requires special encounter conditions.
        never,
        /// Always appears with a hidden ability.
        /// - remark: See LINKME: EncounterSlot5/isHiddenGrotto
        always,
        /// Random, but not 100% guaranteed
        /// - remark: See LINKME: EncounterSlot6XY/isFriendSafari, EncounterSlot6XY/isHorde, EncounterSlot6AO/canDexNav, EncounterSlot6AO/isHorde, EncounterSlot7/isSOS
        possible
}
