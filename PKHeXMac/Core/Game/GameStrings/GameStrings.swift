//
//  GameStrings.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 2/7/24.
//

import Foundation

struct GameStrings: BasicStrings {
    var species: [String]
    
    var items: [String]
    
    var moves: [String]
    
    var abilities: [String]
    
    var types: [String]
    
    var natures: [String]
    
    var eggName: String
    
    var g1Items: [String]
    var g2Items: [String]
    var g3Items: [String]
    var g3ColoItems: [String]
    var g3XDItems: [String]
    var g4Items: [String]
    
    var language: LanguageID
    var languageFilePrefix: String
    
    init(languagePrefix: String) {
        languageFilePrefix = languagePrefix
        language = GameLanguage.getLanguage(lang: languagePrefix)
        
        species = []
        items = []
        moves = []
        abilities = []
        types = []
        natures = []
        eggName = ""
        
        g1Items = []
        g2Items = []
        
        g3Items = []
        g3ColoItems = []
        g3XDItems = []
        g4Items = []
    }
    
    mutating func initialize() {
        g1Items = get(identifier: "ItemsG1", path: "text/items/gen1")
        g2Items = get(identifier: "ItemsG2", path: "text/items/gen2")
    }
    
    func get(identifier: String, path: String = "text") -> [String] {
        GameLanguage.getStrings(id: identifier, lang: languageFilePrefix, type: "text", path: path)
    }
    
    func getItemStrings3(version: GameVersion = .anyGame) -> [String] {
        return []
    }
    
    func getItemStrings8b() -> [String] {
        return []
    }
    
    func getItemStrings9() -> [String] {
        return []
    }
    
    func getItemStrings9a() -> [String] {
        return []
    }
    
    func getItemStrings(context: EntityContext, version: GameVersion = .anyGame) -> [String] {
        switch context {
        case .gen1:
            g1Items
        case .gen2:
            g2Items
        case .gen3:
            g3Items
        case .gen4:
            g4Items
        case .gen8b:
            getItemStrings8b()
        case .gen9:
            getItemStrings9()
        case .gen9a:
            getItemStrings9a()
        default:
            items
        }
    }
}
