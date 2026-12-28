//
//  InventoryItem.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

struct InventoryItem: Identifiable {
    /// Item ID
    var index: Int

    /// Quantity
    var count: Int

    var id: Int {
        index
    }

    mutating func clear() {
        index = 0
        count = 0
    }

    /// Set details for a new item
    mutating func setNewDetails(count: Int) {
        self.count = count
    }

    /// Copies quantity from a previously existing item
    mutating func mergeOverwrite(other: InventoryItem) {
        count = max(count, other.count)
    }
}
