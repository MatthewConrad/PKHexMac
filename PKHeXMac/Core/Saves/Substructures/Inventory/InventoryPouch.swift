//
//  InventoryPouch.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

/// Represents the data in a pouch pocket containing items of a similar type.
protocol InventoryPouch {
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

    // TODO: sorting functions, etc.
}

extension InventoryPouch {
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
}

struct NullPouch: InventoryPouch {
    var type: InventoryType

    var info: any ItemStorage

    var maxCount: Int

    var offset: Int

    var pouchDataSize: Int

    var items: [InventoryItem]

    init(type: InventoryType) {
        self.init(type: type, storage: NullItemStorage(), maxCount: 0, offset: 0, size: 0)
    }

    func getPouch(data: Data) {}
    func setPouch(data: inout Data) {}
}
