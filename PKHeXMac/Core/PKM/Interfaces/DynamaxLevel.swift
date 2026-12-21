//
//  DynamaxLevel.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/4/24.
//

import Foundation

protocol DynamaxLevelReadable {
    var dynamaxLevel: Int { get }
}

/// Exposes info about Dynamax potential.
protocol DynamaxLevelable: DynamaxLevelReadable {
    var dynamaxLevel: Int { get set }
}

extension DynamaxLevelReadable {
    func canHaveDynamaxLevel(pk: PKMProtocol) -> Bool {
        return if pk.isEgg {
            false
        } else {
            // TODO: update when have PK8
            pk is PKMProtocol || Self.canHaveDynamaxLevel(species: pk.species)
        }
    }

    static func canHaveDynamaxLevel(species: Species) -> Bool {
        ![.Zacian, .Zamazenta, .Eternatus].contains(species)
    }

    func getSuggestedDynamaxLevel(pk: PKMProtocol, requested: Int = 10) -> Int {
        self.canHaveDynamaxLevel(pk: pk) ? requested : 0
    }
}
