//
//  PlayerBag1.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/28/26.
//

import Foundation

struct PlayerBag1: PlayerBag {
    typealias Pouch = InventoryPouchGB
    typealias Storage = ItemStorage1

    var pouches: [InventoryPouchGB]
    var info: ItemStorage1 = .instance

    let maxQuantityHaX: Int = .init(UInt8.max)
    
    init(data: Data, offsets: Sav1Offsets) {
        pouches = PlayerBag1.getPouches(info: info, offsets: offsets)
        pouches.loadAll(data: data)
    }

    init(save: Sav1, offsets: Sav1Offsets) {
        self.init(data: save.buffer, offsets: offsets)
    }

    func getMaxCount(type: InventoryType, itemIndex: Int) -> Int {
        if type == .TMHMs && ItemConverter.isItemHM1(itemIndex) {
            return 1
        }
        return getMaxCount(type: type)
    }

    static func getPouches(info: ItemStorage1, offsets: Sav1Offsets) -> [InventoryPouchGB] {
        [
            InventoryPouchGB(type: .Items, storage: info, maxCount: 99, offset: offsets.items, size: 20),
            InventoryPouchGB(type: .PCItems, storage: info, maxCount: 99, offset: offsets.pcItems, size: 50)
        ]
    }
    
    // TODO: copy functions
}
