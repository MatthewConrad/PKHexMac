//
//  EffortValues.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/20/26.
//

import Foundation


/// Logic for working with EVs
enum EffortValues {
    /// Maximum value for a single stat in Gen 1 & 2
    static let max12: Int = Int(UInt16.max)
    
    /// Maximum value for a single stat in Gen 6+
    static let max252: Int = 252
    
    /// Maximum value for a single stat in Gens 3-5
    static let max255: Int = 255
    
    /// Maximum value for the sum of all stats in Gen 3+
    static let max510: Int = 510
    
    // TODO: the rest
}
