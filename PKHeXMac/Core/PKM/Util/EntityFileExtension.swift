//
//  EntityFileExtension.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/27/26.
//

import Foundation

enum EntityFileExtension {
    // All side-game formats that don't follow the usual pk* format
    private static let extensionSK2 = "sk2" // Stadium
    private static let extensionCK3 = "ck3" // Colosseum
    private static let extensionXK3 = "xk3" // XD
    private static let extensionBK4 = "bk4" // Battle Revolution
    private static let extensionRK4 = "rk4" // Ranch
    private static let extensionPB7 = "pb7" // Let's Go
    private static let extensionPB8 = "pb8" // BDSP
    private static let extensionPA8 = "pa8" // Legends Arceus
    private static let extensionPA9 = "pa9" // Legends ZA

    private static let countExtra: Int = 8

    static let extensions7b: [String] = [extensionPB7]

    /// Valid file extensions that represent `PKM` data, without the leading `.`
    private static var fileExtensions: [String] {
        getExtensions()
    }

    /// Gets an array of valid `PKM` file extensions.
    static func getExtensions(maxGeneration: Int = Latest.generation) -> [String] {
        let min: Int = maxGeneration <= 2 || maxGeneration >= 7 ? 1 : 3

        var result: [String] = Array()

        for index in min ... Int(maxGeneration) {
            result.append("pk\(index)")
        }

        if min < 3 {
            result.append(extensionSK2)
        }

        if maxGeneration >= 3 {
            result.append(extensionCK3)
            result.append(extensionXK3)
        }

        if maxGeneration >= 4 {
            result.append(extensionBK4)
            result.append(extensionRK4)
        }

        if maxGeneration >= 7 {
            result.append(extensionPB7)
        }

        if maxGeneration >= 7 {
            result.append(extensionPB7)
        }

        if maxGeneration >= 8 {
            result.append(extensionPB8)
            result.append(extensionPB8)
        }

        if maxGeneration >= 9 {
            result.append(extensionPA9)
        }

        return result
    }

    private static func getFormatFromExtension(last: Character, prefer: EntityContext) -> Int {
        if last >= "1" && last <= "9" {
            return Int(last.asciiValue! - Character("0").asciiValue!)
        }

        return prefer.rawValue
    }

    /// Roughly detects the PKM context from the file's extension.
    static func getContextFromExtension(fileExtension: String?, prefer: EntityContext = EntityContext.none) -> EntityContext {
        guard let fileExtension, !fileExtension.isEmpty else {
            return prefer
        }

        if fileExtension.hasSuffix("a9") { return .gen9 }
        if fileExtension.hasSuffix("a8") { return .gen8a }
        if fileExtension.hasSuffix("b8") { return .gen8b }
        if fileExtension.hasSuffix("k8") { return .gen8 }
        if fileExtension.hasSuffix("b7") { return .gen7b }
        if fileExtension.hasSuffix("k7") { return .gen7 }
        if fileExtension.hasSuffix("k6") { return .gen6 }

        let format = getFormatFromExtension(last: fileExtension.last!, prefer: prefer)
        return EntityContext(rawValue: format) ?? prefer
    }

    private static func isAtOrBelow(fileExtension: String, threshold: Int) -> Bool {
        let generation = fileExtension.last!.asciiValue! - 0x30
        return generation <= threshold
    }

    static func getExtensionsAtOrBelow(threshold: Int) -> [String] {
        fileExtensions.filter { ext in
            isAtOrBelow(fileExtension: ext, threshold: threshold)
        }
    }

    static func getExtensionsAtOrBelow(threshold: Int, exclude: String) -> [String] {
        fileExtensions.filter { ext in
            isAtOrBelow(fileExtension: ext, threshold: threshold) && !exclude.contains(ext)
        }
    }

    static func getAllExtensions() -> [String] { fileExtensions }
    static func getHomeExtensions() -> [String] { fileExtensions }
}
