//
//  PersonalInfo.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/3/24.
//

import Foundation

protocol PersonalInfo: BaseStat, EffortValueYield, GenderDetail, PersonalFormInfo, PersonalAbility, PersonalEgg, PersonalEncounter, PersonalType, PersonalMisc {
    /// Writes entry to raw bytes
    func write() -> [UInt8]

    var gender: Int { get set }
    var expGrowth: Int { get set }
}

/// Originally implemented as `abstract class PersonalInfo`
extension PersonalInfo {
    var ratioMagicGenderless: Int { 255 }
    var ratioMagicFemale: Int { 254 }
    var ratioMagicMale: Int { 0 }

    var dualGender: Bool { self.gender - 1 < 253 }
    var genderless: Bool { self.gender == self.ratioMagicGenderless }
    var onlyFemale: Bool { self.gender == self.ratioMagicFemale }
    var onlyMale: Bool { self.gender == self.ratioMagicMale }

    var formCount: Int { get { 1 } set {} }
    var hasForms: Bool { self.formCount > 1 }

    func hasForm(form: Int) -> Bool {
        return if form == 0 || form >= self.formCount {
            false
        } else if self.formStatsIndex <= 0 {
            false
        } else {
            true
        }
    }

    func formIndex(species: Species, form: Int) -> Int {
        return if !self.hasForm(form: form) {
            species.rawValue
        } else {
            self.formStatsIndex + form - 1
        }
    }

    func isFormWithinRange(form: Int) -> Bool {
        return if form == 0 {
            true
        } else {
            form < self.formCount
        }
    }

    func isSingleGender(gt: Int) -> Bool {
        gt - 1 >= 253
    }

    /// Gets the span of values for a given Gender
    func getGenderMinMax(gender: Int, ratio: Int) -> ClosedRange<Int> {
        switch ratio {
        case self.ratioMagicMale, self.ratioMagicFemale, self.ratioMagicGenderless:
            return 0 ... 255
        default:
            switch gender {
            case 0:
                return ratio ... 255
            case 1:
                return 0 ... (ratio - 1)
            default:
                return 0 ... 255
            }
        }
    }
}

struct BasePersonalInfo: PersonalInfo {
    func write() -> [UInt8] {
        []
    }

    var gender: Int = 0

    var expGrowth: Int = 0

    var HP: Int = 0
    var ATK: Int = 0
    var DEF: Int = 0
    var SPA: Int = 0
    var SPD: Int = 0
    var SPE: Int = 0
    var EV_HP: Int = 0
    var EV_ATK: Int = 0
    var EV_DEF: Int = 0
    var EV_SPA: Int = 0
    var EV_SPD: Int = 0
    var EV_SPE: Int = 0

    var formStatsIndex: Int = 0

    let abilityCount: Int = 0

    func getIndex(ability: Ability) -> Int {
        0
    }

    func getAbility(index: Int) -> Ability {
        .None
    }

    func getAbilities() -> [Ability] {
        []
    }

    var group1: Int = 0
    var group2: Int = 0

    var baseEXP: Int = 0

    var hatchCycles: Int = 0
    var catchRate: Int = 0
    var escapeRate: Int = 0

    var baseFriendship: Int = 0

    var type1: Int = 0
    var type2: Int = 0

    var evoStage: Int = 0

    var color: Int = 0
    var height: Int = 0
    var weight: Int = 0
}
