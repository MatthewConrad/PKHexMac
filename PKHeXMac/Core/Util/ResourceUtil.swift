//
//  ResourceUtil.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/7/24.
//

import Foundation

enum ResourceUtil {
    static let stringListCache: [String: [String]] = [:]

    static func fastSplit(s: String?) -> [String] {
        if s?.count == 0 {
            return []
        }

        return s?.components(separatedBy: .newlines) ?? []
    }

    static func getStringResource(name: String, path: String) -> String? {
        if let resourceUrl = Bundle.main.url(forResource: name, withExtension: "txt", subdirectory: path) {
            return try? String(contentsOf: resourceUrl, encoding: .utf8)
        }

        return nil
    }

    static func getBinaryResource(name: String, path: String) -> Data? {
        if let resourceUrl = Bundle.main.url(forResource: name, withExtension: "", subdirectory: path) {
            return try? Data(contentsOf: resourceUrl)
        }

        return nil
    }

    static func getCachedStringList(fileName: String) -> [String]? {
        return lock(obj: stringListCache) {
            stringListCache[fileName]
        }
    }

    static func getStringList(fileName: String, path: String = "") -> [String] {
        let cached = getCachedStringList(fileName: fileName)

        return cached != nil ? cached! : fastSplit(s: getStringResource(name: fileName, path: path))
    }

    static func getStringList(fileName: String, langCode: String, type: String = "text", path: String = "") -> [String] {
        getStringList(fileName: getFullResourceName(fileName: fileName, langCode: langCode, type: type), path: path)
    }

    static func getFullResourceName(fileName: String, langCode: String, type: String) -> String {
        return "\(type)_\(fileName)_\(langCode)"
    }

    static func getFileTest() -> Data? {
        guard let path2 = Bundle.main.url(forResource: "personal_rb", withExtension: "", subdirectory: "byte/personal") else {
            fatalError("Could not read file")
        }

        let data = try? Data(contentsOf: path2)

        return data
    }

    static func getTextFileTest() -> String? {
        guard let path = Bundle.main.url(forResource: "badwords", withExtension: "txt", subdirectory: "text") else {
            fatalError("could not read file")
        }

        let data = try? String(contentsOf: path, encoding: .utf8)

        return data
    }

    static func getByteTest() -> Data? {
        guard let bytePath = Bundle.main.url(forResource: "twitchplays_red", withExtension: "sav", subdirectory: "saves") else {
            fatalError("Could not read file")
        }

        let data = try? Data(contentsOf: bytePath)
        return data
    }
}
