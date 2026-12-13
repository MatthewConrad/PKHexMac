//
//  GroundTileType.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/5/24.
//

import Foundation

/// Ground tile type the a ``PKMProtocol`` was encountered from.
/// - remark: Used in Gen 4 games; set based on overworld tile player is standing on when a PKM is obtained.
enum GroundTileType: Int {
    case none = 0, // no animation for the tile
         sand = 1, // obtainable only via HG/SS
         grass = 2,
         puddle = 3, // no encounters from this tile type
         rock = 4,
         cave = 5,
         snow = 6, // no encounters from this tile type
         water = 7,
         ice = 8, // no encounters from this tile type
         building = 9,
         marsh = 10,
         bridge = 11, // no encounters from this tile type
         maxDP = 12, // unspecific, catch-all for D/P undefined tiles

         // added tile types in Pt
         // no encounters from these tile types
         elite4_1 = 13, // Elite Four Room #1
         elite4_2 = 14,
         elite4_3 = 15,
         elite4_4 = 16,
         elite4_M = 17, // Elite Four Champion Room
         distortionSideways = 18, // Distortion World (not Giratina)
         battleTower = 19,
         battleFactory = 20,
         battleArcade = 21,
         battleCastle = 22,
         battleHall = 23,

         distortion = 24,
         maxPt = 25 // unspecific, catch-all for Pt undefined tiles

    static let ValidTileTypes: [GroundTileType] = [.none, .sand, .grass, .rock, .cave, .water, .building, .marsh, .maxDP, .distortion, .maxPt]
}
