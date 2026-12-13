//
//  SaveFileRevision.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/29/26.
//

import Foundation

/// Exposes information to differentiate the save file from other patches of the same game.
protocol SaveFileRevision {
    /// Incremented magic number to differentiate available feature sets
    var saveRevision: Int { get }

    /// Magic string to differentiate available feature sets
    var saveRevisionString: String { get }
}
