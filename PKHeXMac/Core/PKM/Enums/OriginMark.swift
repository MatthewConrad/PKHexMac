//
//  OriginMark.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

/// Displayed origin mark, indicating the group of games a ``PKMProtocol`` originated from.
enum OriginMark {
    case none, gen6Pentagon, gen7Clover, gen8Galar, gen8Trio, gen8Arc, gen9Paldea, gameBoy, gameBoyAdvance, go, letsGo

    static func getOriginMark(pk: PKMProtocol) -> OriginMark {
        return if pk.VC {
            .gameBoy
        } else if pk.GO {
            .go
        } else if pk.LGPE {
            .letsGo
        } else if pk.Gen6 {
            .gen6Pentagon
        } else if pk.Gen7 {
            .gen7Clover
        } else if pk.SWSH {
            .gen8Galar
        } else if pk.BDSP {
            .gen8Trio
        } else if pk.LA {
            .gen8Arc
        } else if pk.SV {
            .gen9Paldea
        } else {
            .none
        }
    }
}

