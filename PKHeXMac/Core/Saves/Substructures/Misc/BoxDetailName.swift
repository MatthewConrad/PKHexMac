//
//  BoxDetailName.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 1/1/27.
//

import Foundation

/// Provides details about Box names within a save file.
protocol BoxDetailNameReadable: AnyObject {
    func getBoxName(index: Int) -> String
}

/// Provides details and setters for Box names within a save file.
protocol BoxDetailName: BoxDetailNameReadable {
    func setBoxName(index: Int, value: String)
}

extension BoxDetailName {
    static func getDefaultBoxName(index: Int, isCaps: Bool = false) -> String {
        let base = "Box \(index + 1)"

        return isCaps ? base.uppercased(with: .autoupdatingCurrent) : base
    }

    static func getDefaultBoxNameJapanese(index: Int) -> String {
        "ボックス\(index + 1)"
    }

    func moveBoxName(original: Int, insertBefore: Int) {
        if original == insertBefore {
            return
        }

        let value = getBoxName(index: original)

        let step = original < insertBefore ? 1 : -1

        for index in stride(from: original, to: insertBefore, by: step) {
            setBoxName(index: index, value: getBoxName(index: index + step))
        }

        setBoxName(index: insertBefore, value: value)
    }

    func swapBoxNames(_ box1: Int, _ box2: Int) {
        if box1 == box2 {
            return
        }

        let (name1, name2) = (getBoxName(index: box1), getBoxName(index: box2))

        setBoxName(index: box2, value: name1)
        setBoxName(index: box1, value: name2)
    }
}
