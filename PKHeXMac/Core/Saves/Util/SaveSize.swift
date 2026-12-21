//
//  SaveSize.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

/// Contains information about buffer size for Save files.
/// - remark: Originally part of `SaveUtil` class.
enum SaveSize {
    
    static let gen1 = 0x8000;
    static let gen1StadiumJ = gen1
    static let gen1StadiumF = 0x1FF00
    static let gen1Stadium = 0x20000
    
    static let gen2J = 0x10000
    static let gen2U = 0x8000
    static let gen2StadiumF = gen1StadiumF
    static let gen2Stadium = gen1Stadium
    
    static let gen3Half = 0x10000
    static let gen3 = 0x20000
    static let gen3Colosseum = 0x60000
    static let gen3XD = 0x56000
    static let gen3Box = 0x76000
    
    static let gen4 = 0x80000
    static let gen4BR = 0x380000
    
    static let gen5 = 0x80000
    static let gen5BW = 0x24000
    static let gen5B2W2 = 0x26000
    
    static let gen6XY = 0x65600
    static let gen6ORAS = 0x76000
    static let gen6ORASDemo = 0x5A00
    
    static let gen7SM = 0x6BE00
    static let gen7USUM = 0x6CC00
    static let gen7GG = 0x100000
    
    static let gen8SWSH = 0x1716B3 // 1.0
    static let gen8SWSH_1 = 0x17195E // 1.0 -> 1.1
    static let gen8SWSH_2 = 0x180B19 // 1.0 -> 1.1 -> 1.2
    static let gen8SWSH_2B = 0x180AD0 // 1.0 -> 1.2
    static let gen8SWSH_3 = 0x1876B1 // 1.0 -> 1.1 -> 1.2 -> 1.3
    static let gen8SWSH_3A = 0x187693 // 1.0 -> 1.1 -> 1.3
    static let gen8SWSH_3B = 0x187668 // 1.0 -> 1.2 -> 1.3
    static let gen8SWSH_3C = 0x18764A // 1.0 -> 1.3
    
    static let gen8BDSP = 0xE9828
    static let gen8BDSP_1 = 0xEDC20
    static let gen8BDSP_2 = 0xEED8C
    static let gen8BDSP_3 = 0xEF0A4
    
    static let gen8PLA = 0x136DDE
    static let gen8PLA_1 = 0x13AD06
    
    static let gen9_0 = 0x31626F // 1.0
    static let gen9_0A = 0x31627C // 1.0 + multiplayer
    static let gen9_1 = 0x319DB3 // 1.0.1
    static let gen9_1A = 0x319DC0 // 1.0.1 + multiplayer
    
    
    static let gen9_3 = 0x319DC3 // 1.1.0
    // TODO: remaining SV constants
    
    static let gen9ZA_1 = 0x2F3284
    static let gen9ZA_1A = 0x2F3289 // +5 for Ranked bug fix boolean block
    static let gen9ZA_2 = 0x309FA6 // Mega dimension DLC
    static let gen9ZA_2A = 0x309FB3 // DLC + Ranked bug fix
}
