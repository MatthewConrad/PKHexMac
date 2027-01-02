//
//  TrainerInfo.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/10/24.
//

import Foundation

protocol TrainerInfo: TrainerID32, GameVersionable, Generational, Contextual {
    var OT: String { get }
    var gender: Gender { get }
    var language: LanguageID { get }
}

extension TrainerInfo {
    private func isMatchVersion(pk: PKMProtocol) -> Bool {
        return if self.version == pk.version {
            true
        } else if pk.GO_LGPE {
            [.letsGoPikachu, .letsGoEevee].contains(self.version)
        } else {
            false
        }
    }
    
    /// Copies ``TrainerInfo`` to a ``PKMProtocol`` object.
    func applyTo(pk: inout PKMProtocol) {
        pk.originalTrainerName = self.OT
        pk.TID16 = self.TID16
        pk.SID16 = pk.format < 3 || pk.VC ? 0 : self.SID16
        pk.originalTrainerGender = self.gender.rawValue
        pk.language = self.language.rawValue
        pk.version = self.version

        guard var pkOrigin = pk as? RegionOrigin else {
            return
        }

        guard let trOrigin = self as? RegionOrigin else {
            return
        }

        pkOrigin.copyRegionOrigin(from: trOrigin)
    }
    

    

    /// Checks if matches the PKM's original trainer data, ignoring version.
    func isFromTrainerNoVersion(pk: PKMProtocol) -> Bool {
        return if self.ID32 != pk.ID32 {
            false
        } else if self.OT != pk.originalTrainerName {
            false
        } else if pk.format == 3 {
            true // Gen3 does not check OT Gender nor Pokemon Version
        } else if self.gender.rawValue != pk.originalTrainerGender {
            if pk.format == 2, let cd = pk as? CatchableGen2 {
                cd.caughtData == 0
            } else {
                false
            }
        } else {
            true
        }
    }

    /// Checks trainer match if entity is still an Egg
    func isFromTrainerEgg(pk: PKMProtocol) -> Bool {
        return if self.context != pk.context {
            false
        } else if self.ID32 != pk.ID32 {
            false
        } else if self.gender.rawValue != pk.originalTrainerGender {
            false
        } else if self.version != pk.version {
            // TODO: restore after PK9
//            if let pk9 = pk as? PK9, pk9.version == .AnyGame {
//                true
//            } else {
//                false
//            }
            false
        } else if self.OT != pk.originalTrainerName {
            false
        } else {
            true
        }
    }

    /// Checks if the Trainer Info matches the PKM's original trainer data
    func isFromTrainer(pk: PKMProtocol) -> Bool {
        return if pk.isEgg {
            self.isFromTrainer(pk: pk)
        } else if !self.isFromTrainerNoVersion(pk: pk) {
            false
        } else {
            self.isMatchVersion(pk: pk)
        }
    }
}
