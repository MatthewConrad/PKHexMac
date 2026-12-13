//
//  Latest.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation


/// Values for the latest/most-recent game for `PKM` data and manipulation
enum Latest {
    
    static let context: EntityContext = EntityContext.gen9
    
    static let version: GameVersion = GameVersion.SV
    
    static let generation: Int = 9
}
