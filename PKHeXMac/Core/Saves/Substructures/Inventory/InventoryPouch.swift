//
//  InventoryPouch.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

/// Represents the data in a pouch pocket containing items of a similar type.
protocol InventoryPouch: AnyObject, Identifiable {
    var id: String { get }
    
    var type: InventoryType { get set }

    /// Valid IDs that may be stored in the pouch
    var info: ItemStorage { get set }

    /// Max quantity for a given item that can be stored in the pouch
    var maxCount: Int { get set }

    /// Offset that the items were read from
    var offset: Int { get set }

    /// Size of the backing byte array that represents the pouch
    var pouchDataSize: Int { get set }

    var items: [InventoryItem] { get set }

    var isCramped: Bool { get }

    init()
    init(type: InventoryType, storage: ItemStorage, maxCount: Int, offset: Int, size: Int)

    /// Reads the pouch from the backing `data`
    func getPouch(data: Data)

    /// Writes the pouch to the backing data
    func setPouch(data: inout Data)

    func getEmpty(itemID: Int, count: Int) -> InventoryItem
}

extension InventoryPouch {
    /// Count of item slots occupied in the pouch.
    var count: Int {
        items.count { $0.count > 0 }
    }

    /// Checks if the player may run out of bag space when there are too many unique items to fit into the pouch.
    var isCramped: Bool {
        info.getItems(type: type).count >= items.count
    }

    init() {
        self.init()
    }

    init(type: InventoryType, storage: ItemStorage, maxCount: Int, offset: Int, size: Int) {
        self.init()
        self.type = type
        self.info = storage
        self.maxCount = maxCount
        self.offset = offset
        self.pouchDataSize = size > -1 ? size : storage.getItems(type: type).count

        self.items = []
    }

    private static func compare<T: Comparable>(_ item1: Int, _ item2: Int, list: [T], isReverse: Bool) -> Bool {
        if item1 == 0 || item1 >= list.count {
            return false
        }

        if item2 == 0 || item2 >= list.count {
            return true
        }

        let val1 = list[item1], val2 = list[item2]

        return isReverse ? val1 > val2 : val1 <= val2
    }

    private static func compare(_ item1: Int, _ item2: Int, isReverse: Bool) -> Bool {
        if item1 == 0 {
            return false
        }

        if item2 == 0 {
            return true
        }

        return isReverse ? item1 > item2 : item1 <= item2
    }

    /// Orders ``items`` based on ``InventoryItem/count``.
    func sortByCount(isReverse: Bool = false) {
        items.sort(by: { item1, item2 in
            Self.compare(item1.count, item2.count, isReverse: isReverse)
        })
    }

    /// Orders ``items`` based on ``InventoryItem/index``.
    func sortByIndex(isReverse: Bool = false) {
        items.sort(by: { item1, item2 in
            Self.compare(item1.index, item2.index, isReverse: isReverse)
        })
    }

    /// Orders ``items`` based on the mapping of ``InventoryItem/index`` to a `list` of names.
    func sortByNames(_ names: [String], isReverse: Bool = false) {
        items.sort(by: { item1, item2 in
            Self.compare(item1.count, item2.count, list: names, isReverse: isReverse)
        })
    }

    /// Clears invalid items.
    func sanitize(maxItemID: Int) {
        var counter = 0
        for index in 0 ..< items.count {
            let item = items[index]

            if item.index <= maxItemID {
                items[counter] = item
                counter += 1
            }
        }

        while counter < items.count {
            items[counter] = getEmpty(itemID: 0, count: 0)
            counter += 1
        }
    }

    /// Clears all item slots with a quantity of zero and shifts any subsequent item slot up.
    /// - remark: Originally `ClearCount0`
    func clearZeroCountItems() {
        var counter = 0
        for index in 0 ..< items.count {
            if items[index].count != 0 {
                items[counter] = items[index]
                counter += 1
            }
        }

        while counter < items.count {
            items[counter] = getEmpty(itemID: 0, count: 0)
            counter += 1
        }
    }

    /// Clears all items in the pouch.
    /// - remark: Omitted variants in original that accept a predicate, as they do not appear to be used.
    func removeAll() {
        for index in 0 ..< items.count {
            items[index].clear()
        }
    }

    /// Changes all item quantities to `count`, using pouch rules.
    func modifyAllCount(bag: any PlayerBag, count: Int = -1) {
        for index in 0 ..< items.count {
            if items[index].index != 0 {
                items[index].count = bag.clamp(type: type, itemIndex: items[index].index, requestVal: count)
            }
        }
    }

    func giveItem(itemID: Int, bag: any PlayerBag, count: Int = -1) {
        let adjustedCount = count <= 0 ? bag.getMaxCount(type: type, itemIndex: itemID) : count

        let existingIndex = findIndexFirstMatchingSlot(itemID)
        if existingIndex != nil {
            addCountTo(item: &items[existingIndex!], bag: bag, count: adjustedCount)
            return
        }

        let emptyIndex = findIndexFirstEmptySlot()
        if emptyIndex == nil {
            return
        }

        items[emptyIndex!].index = itemID
        items[emptyIndex!].setNewDetails(count: bag.clamp(type: type, itemIndex: itemID, requestVal: adjustedCount))
    }

    func giveAllItems(_ newItemIDs: [Int], bag: any PlayerBag, count: Int = -1) {
        for index in 0 ..< items.count {
            items[index].clear()
        }

        for index in 0 ..< newItemIDs.count {
            if bag.isLegal(type: type, itemIndex: newItemIDs[index], itemCount: count) {
                giveItem(itemID: newItemIDs[index], bag: bag, count: count)
            }
        }
    }

    func addCountTo(item: inout InventoryItem, bag: any PlayerBag, count: Int) {
        let newCount = item.count + count

        item.count = bag.clamp(type: type, itemIndex: item.index, requestVal: newCount)
    }

    func findIndexFirstMatchingSlot(_ itemID: Int) -> Int? {
        items.firstIndex { $0.index == itemID }
    }

    func findIndexFirstEmptySlot() -> Int? {
        findIndexFirstMatchingSlot(0)
    }

    func getAllItems() -> [Int] {
        info.getItems(type: type)
    }

    func canContain(itemID: Int) -> Bool {
        info.getItems(type: type).contains(itemID)
    }

    func hasItem(itemID: Int) -> Bool {
        items.contains { $0.index == itemID && $0.count > 0 }
    }
}

extension Collection where Element: InventoryPouch {
    func loadAll(data: Data) {
        for pouch in self {
            pouch.getPouch(data: data)
        }
    }

    func saveAll(data: inout Data) {
        for pouch in self {
            pouch.setPouch(data: &data)
        }
    }
}

class NullPouch: InventoryPouch {
    let id = "NullPouch"

    var type: InventoryType

    var info: any ItemStorage

    var maxCount: Int

    var offset: Int

    var pouchDataSize: Int

    var items: [InventoryItem]

    required init(type: InventoryType, storage: any ItemStorage, maxCount: Int, offset: Int, size: Int) {
        self.type = type
        self.info = storage
        self.maxCount = maxCount
        self.offset = offset
        self.pouchDataSize = size
        self.items = []
    }

    convenience init(type: InventoryType) {
        self.init(type: type, storage: NullItemStorage(), maxCount: 0, offset: 0, size: 0)
    }

    func getPouch(data: Data) {}
    func setPouch(data: inout Data) {}
    func getEmpty(itemID: Int = 0, count: Int = 0) -> InventoryItem {
        InventoryItem(index: itemID, count: count)
    }
}
