//
//  PlayerBag.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

protocol PlayerBag {
    var pouches: [InventoryPouch] { get set }

    var info: ItemStorage { get set }

    var maxQuantityHaX: Int { get }

    /// Gets the pouch for the specified inventory type
    func getPouch(type: InventoryType) -> InventoryPouch

    /// Gets the base max count for the specified pouch
    func getMaxCount(type: InventoryType) -> Int

    /// Gets the max count for the specific item in the specified pouch
    func getMaxCount(type: InventoryType, itemIndex: Int) -> Int

    /// Gets a suggested count for an item after applying pouch-specific rules
    func clamp(type: InventoryType, itemIndex: Int, requestVal: Int) -> Int

    /// Validates and clamps an item count for the specified pouch
    func isQuantitySane(quantity: inout Int, type: InventoryType, itemIndex: Int, hasNew: Bool, HaX: Bool) -> Bool

    /// Checks whether an item is legal for the specified pouch
    func isLegal(type: InventoryType, itemIndex: Int, itemCount: Int) -> Bool

    /*
     /// Persists pouch edits back to the save data source
     func copyTo(save: inout SaveFile)
      */
}

extension PlayerBag {
    var maxQuantityHaX: Int {
        Int(UInt16.max)
    }

    func getPouch(type: InventoryType) -> InventoryPouch {
        guard let pouch = pouches.first(where: {
            $0.type == type
        }) else {
            return NullPouch(type: type)
        }

        return pouch
    }

    func getMaxCount(type: InventoryType) -> Int {
        getPouch(type: type).maxCount
    }

    func getMaxCount(type: InventoryType, itemIndex: Int) -> Int {
        getMaxCount(type: type)
    }

    func clamp(type: InventoryType, itemIndex: Int, requestVal: Int) -> Int {
        min(max(0, requestVal), getMaxCount(type: type, itemIndex: itemIndex))
    }

    func isQuantitySane(quantity: inout Int, type: InventoryType, itemIndex: Int, hasNew: Bool, HaX: Bool) -> Bool {
        if HaX {
            quantity = min(max(0, quantity), maxQuantityHaX)
            return true
        }

        if itemIndex == 0 {
            quantity = 0
            return true
        }

        if quantity <= 0 {
            quantity = 0
            return hasNew
        }

        quantity = clamp(type: type, itemIndex: itemIndex, requestVal: quantity)
        return true
    }

    func isLegal(type: InventoryType, itemIndex: Int, itemCount: Int) -> Bool {
        info.isLegal(type: type, itemIndex: itemIndex, itemCount: itemCount)
    }
}

final class EmptyPlayerBag: PlayerBag {
    var info: any ItemStorage

    var pouches: [any InventoryPouch]

    /* func copyTo(save: inout any SaveFile) {} */

    init() {
        info = ItemStorage1.instance
        pouches = []
    }
}
