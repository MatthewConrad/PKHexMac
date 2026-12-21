//
//  ObedienceLevelable.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/18/24.
//

import Foundation

/// Exposes information about the level the Pokemon was obtained.
protocol ObedienceLevelReadable {
    /// Indicates the level the Pokemon was obtained by the current handler.
    var obedienceLevel: Int { get }
}

protocol ObedienceLevelable: ObedienceLevelReadable {
    var obedienceLevel: Int { get set }
}

extension ObedienceLevelable {
    func getSuggestedObedienceLevel(pk: PKMProtocol, originalMet: Int) -> Int {
        // Box Legend ride-able is default 0;  everything else is met level
        return if [.Koraidon, .Miraidon].contains(pk.species) && pk.form != 0 {
            0
        } else if ![.scarlet, .violet].contains(pk.version) {
            0 // TODO: implement pk.currentLevel
        } else {
            originalMet // can assume min-level
        }
    }
}
