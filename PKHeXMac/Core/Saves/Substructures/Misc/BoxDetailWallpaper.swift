//
//  BoxDetailWallpaper.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 1/1/27.
//

import Foundation

/// Provides details about Box wallpaper values within a save file.
protocol BoxDetailWallpaper: AnyObject {
    func getBoxWallpaper(index: Int) -> Int

    func setBoxWallpaper(index: Int, value: Int)
}

extension BoxDetailWallpaper {
    func moveBoxWallpaper(original: Int, insertBefore: Int) {
        if original == insertBefore {
            return
        }

        let value = getBoxWallpaper(index: original)

        let step = original < insertBefore ? 1 : -1

        for index in stride(from: original, to: insertBefore, by: step) {
            setBoxWallpaper(index: index, value: getBoxWallpaper(index: index + step))
        }
        
        setBoxWallpaper(index: insertBefore, value: value)
    }

    func swapBoxWallpapers(_ box1: Int, _ box2: Int) {
        if box1 == box2 {
            return
        }

        let (paper1, paper2) = (getBoxWallpaper(index: box1), getBoxWallpaper(index: box2))

        setBoxWallpaper(index: box2, value: paper1)
        setBoxWallpaper(index: box1, value: paper2)
    }
}
