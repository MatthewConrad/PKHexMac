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

    static func getStringResource(name: String) -> String? {
        if let resourceUrl = Bundle.main.url(forResource: name, withExtension: "txt") {
            var usedEncoding = String.Encoding.utf8
            return try? String(contentsOf: resourceUrl, usedEncoding: &usedEncoding)
        }

        return nil
    }

    static func getBinaryResource(name: String, path: String) -> Data? {
        if let resourceUrl = Bundle.main.url(forResource: name, withExtension: "") {
            return try? Data(contentsOf: resourceUrl)
        }

        return nil
    }

    static func getCachedStringList(fileName: String) -> [String]? {
        return lock(obj: stringListCache) {
            stringListCache[fileName]
        }
    }

    static func getStringList(fileName: String) -> [String] {
        let cached = getCachedStringList(fileName: fileName)

        return cached != nil ? cached! : fastSplit(s: getStringResource(name: fileName))
    }

    static func getStringList(fileName: String, langCode: String, type: String = "text") -> [String] {
        let name = getFullResourceName(fileName: fileName, langCode: langCode, type: type)

        debugPrint(name)

        return getStringList(fileName: getFullResourceName(fileName: fileName, langCode: langCode, type: type))
    }

    static func getFullResourceName(fileName: String, langCode: String, type: String) -> String {
        return "\(type)_\(fileName)_\(langCode)"
    }

    static func getFileTest() -> Data? {
        guard let path2 = Bundle.main.url(forResource: "personal_rb", withExtension: "") else {
            fatalError("Could not read file")
        }

        let data = try? Data(contentsOf: path2)

        return data
    }

    static func getTextFileTest() -> String? {
        guard let path = Bundle.main.url(forResource: "badwords", withExtension: "txt") else {
            fatalError("could not read file")
        }

        let data = try? String(contentsOf: path, encoding: .utf8)

        return data
    }

    static func getByteTest() -> Data? {
        guard let bytePath = Bundle.main.url(forResource: "twitchplays_red", withExtension: "sav") else {
            fatalError("Could not read file")
        }

        let data = try? Data(contentsOf: bytePath)
        return data
    }
}
