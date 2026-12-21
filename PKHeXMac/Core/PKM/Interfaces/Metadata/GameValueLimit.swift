//
//  GameValueLimit.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/3/24.
//

import Foundation

struct GameValueLimit {
    var maxSpecies: Species
    var maxMove: Move
    var maxItemID: Int
    var maxAbility: Ability
    var maxBall: Ball

    var maxIV: Int
    var maxEV: Int

    var maxMoney: Int
    var maxCoins: Int

    var maxLengthOT: Int
    var maxLengthNickname: Int

    var maxGameVersion: GameVersion
    var minGameVersion: GameVersion
}

protocol GameValueLimitable {
    var limits: GameValueLimit { get }
}
