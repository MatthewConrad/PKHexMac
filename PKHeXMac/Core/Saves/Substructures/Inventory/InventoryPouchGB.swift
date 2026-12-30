//
//  InventoryPouchGB.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/28/26.
//

import Foundation

class InventoryPouchGB: InventoryPouch {
    var type: InventoryType
    var info: ItemStorage
    var maxCount: Int
    var offset: Int

    var pouchDataSize: Int
    var items: [InventoryItem]

    var id: String {
        String(describing: type)
    }

    required init(type: InventoryType, storage: any ItemStorage, maxCount: Int, offset: Int, size: Int) {
        self.type = type
        self.info = storage
        self.maxCount = maxCount
        self.offset = offset
        self.pouchDataSize = size > -1 ? size : storage.getItems(type: type).count

        self.items = []
    }

    func getPouch(data: Data) {
        let legal = info.getItems(type: type)

        var items = Array(repeating: getEmpty(), count: pouchDataSize)

        if type == .TMHMs {
            var count = 0
            for index in 0 ..< items.count {
                if data[offset + index] != 0 {
                    items[count] = InventoryItem(index: legal[index], count: Int(data[offset + index]))
                    count += 1
                }
            }
        } else {
            let numStored = data[offset] > pouchDataSize ? 0 : Int(data[offset])

            for index in 0 ..< numStored {
                items[index] = switch type {
                case .KeyItems:
                    InventoryItem(index: Int(data[offset + index + 1]), count: 1)
                default:
                    InventoryItem(index: Int(data[offset + (index * 2) + 1]), count: Int(data[offset + (index * 2) + 2]))
                }
            }
        }

        self.items = items
    }

    func setPouch(data: inout Data) {
        guard items.count == pouchDataSize else {
            fatalError("Item count must match pouch size.")
        }

        clearZeroCountItems()

        switch type {
        case .TMHMs:
            let legal = info.getItems(type: type)

            for item in items {
                let index = legal.firstIndex(of: item.index)

                if index != nil {
                    data[offset + index!] = UInt8(item.count)
                }
            }

            data[offset + 1 + (2 * count)] = 0xFF
        case .KeyItems:
            data[offset] = UInt8(count)

            for index in 0 ..< items.count {
                let item = items[index]

                data[offset + index + 1] = UInt8(item.index)
            }

            data[offset + 1 + count] = 0xFF
        default:
            data[offset] = UInt8(count)

            for index in 0 ..< items.count {
                let item = items[index]

                data[offset + (index * 2) + 1] = UInt8(item.index)
                data[offset + (index * 2) + 2] = UInt8(item.count)
            }

            data[offset + 1 + (2 * count)] = 0xFF
        }
    }

    func getEmpty(itemID: Int = 0, count: Int = 0) -> InventoryItem {
        InventoryItem(index: itemID, count: count)
    }
}
