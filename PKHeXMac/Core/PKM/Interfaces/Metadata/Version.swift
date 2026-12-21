//
//  Version.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/4/24.
//

import Foundation

/// Exposes a ``GameVersion`` to see where the data originated.
protocol GameVersionable {
    /// Game version the data originated in.
    var version: GameVersion { get }
}

extension GameVersionable {
    func canBeReceivedBy(game: GameVersion) -> Bool {
        self.version.contains(game: game)
    }

    func getSingleVersion() -> GameVersion {
        self.version.getSingleVersion()
    }

    func getCompatibleVersion(prefer: GameVersion) -> GameVersion {
        return if self.canBeReceivedBy(game: prefer) || self.version == .anyGame {
            prefer
        } else {
            self.getSingleVersion()
        }
    }
}
