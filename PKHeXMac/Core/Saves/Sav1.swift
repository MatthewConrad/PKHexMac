//
//  Sav1.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

@Observable class Sav1: SaveFile<PK1>, SaveFileDetails, LanguageDeviantSave {
    /// Chunk of memory to store unpacked box, party, etc. data
    let reserved: Data = .init(count: 0x8000)
    
    private var offsets: Sav1Offsets
    
    var isVirtualConsole: Bool {
        guard let fileName = metadata.fileName else {
            return false
        }
        
        return state.isExportable && fileName.hasPrefix("sav") && fileName.contains(".dat")
    }
    
    var japanese: Bool = false
    let korean: Bool = false
    var saveRevision: Int {
        japanese ? 0 : 1
    }
    
    var saveRevisionString: String {
        "\(japanese ? "-J" : "-U") \(isVirtualConsole ? "[VC]" : "[GB]")"
    }
    
    var stringLength: Int {
        // TODO: replace with constants from GBPKML
        japanese ? 6 : 11
    }
    
    init(buffer: Data, language: LanguageID = .english, version: GameVersion = .RBY, isExportable: Bool = true) {
        let japanese = language == .japanese
        let offsets = japanese ? Sav1Offsets.japanese : Sav1Offsets.intl
        
        self.offsets = offsets
        self.japanese = japanese
        self.inventory = PlayerBag1(data: buffer, offsets: offsets)
        
        super.init(buffer: buffer, isExportable: isExportable)
        
        self.limits = GameValueLimit(maxSpecies: Legal.MaxSpeciesID_1, maxMove: Legal.MaxMoveID_1, maxItemID: Legal.MaxItemID_1, maxAbility: Legal.MaxAbilityID_1, maxBall: .none, maxIV: 15, maxEV: EffortValues.maxGens12, maxMoney: 999999, maxCoins: 9999, maxLengthOT: japanese ? 5 : 7, maxLengthNickname: japanese ? 5 : 10, maxGameVersion: .RBY, minGameVersion: .anyGame)
        
        self.language = language
        self.japanese = japanese
        
        let starter = Species(intValue: Int(buffer[offsets.starter]))
        
        let pikaFriendship = buffer[offsets.pikaFriendship]
        
        let adjustedVersion = if version != .RB && version != .yellow {
            if starter != .None {
                starter == .Pikachu ? GameVersion.yellow : .RB
            } else {
                pikaFriendship != 0 ? GameVersion.yellow : .RB
            }
        } else {
            version
        }
        self.version = adjustedVersion
        
        self.partyBuffer = reserved
        self.boxBuffer = reserved
        
        if areBoxesInitialized {
            for index in 0 ..< boxCount {
                if index == currentBox {
                    continue
                }
                
                let offset = getBoxRawDataOffset(index: index)
                let src = buffer[offset ..< offset + sizeBoxList]

                let unpacked = PokeList1.unpack(src, stringLength: stringLength, capacity: slotPerBoxCount, isParty: false)
                let boxStartOffset = index * sizeBoxAsSingles
                
                boxBuffer.replaceSubrange(boxStartOffset ..< boxStartOffset + unpacked.count, with: unpacked)
            }
        }
        
        if currentBox < boxCount {
            let src = buffer[offsets.currentBox ..< offsets.currentBox + sizeBoxList]
            let unpacked = PokeList1.unpack(src, stringLength: stringLength, capacity: slotPerBoxCount, isParty: false)
            let currentBoxStartOffset = currentBox * sizeBoxAsSingles
            
            boxBuffer.replaceSubrange(currentBoxStartOffset ..< currentBoxStartOffset + unpacked.count, with: unpacked)
        }
        
        let partySrc = buffer[offsets.party ..< offsets.party + sizePartyList]
        let partyUnpacked = PokeList1.unpack(partySrc, stringLength: stringLength, capacity: 6, isParty: true)
        let partyStartOffset = getPartyOffset(slot: 0)
        
        partyBuffer.replaceSubrange(partyStartOffset ..< partyStartOffset + partyUnpacked.count, with: partyUnpacked)
        
        // unpack day care
    }
    
    convenience init(language: LanguageID, version: GameVersion = .RBY) {
        let buffer = Data(capacity: SaveSize.gen1)
        
        self.init(buffer: buffer, language: language, version: version, isExportable: false)
    }
    
    override var pkmExtensions: [String] {
        EntityFileExtension.getExtensionsAtOrBelow(threshold: 2)
    }
    
    var personalTable: PersonalTable1 {
        version == .yellow ? PersonalTables.yellow : PersonalTables.redBlue
    }
    
    // MARK: From TrainerInfo
    
    override var generation: Int {
        1
    }
    
    // MARK: Other Player Info
    
    var inventory: PlayerBag1
    
    // MARK: General PKM/Slot Storage
    
    override var sizeStored: Int {
        japanese ? PokeCrypto.SIZE_1JLIST : PokeCrypto.SIZE_1ULIST
    }
    
    override var sizeParty: Int {
        sizeStored
    }
    
    var sizePartyList: Int {
        (((stringLength * 2) + PokeCrypto.SIZE_1PARTY + 1) * maxPartyCount) + 2
    }
    
    var sizeBoxAsSingles: Int {
        slotPerBoxCount * sizeStored
    }
    
    var sizeBoxList: Int {
        (((stringLength * 2) + PokeCrypto.SIZE_1STORED + 1) * slotPerBoxCount) + 2
    }
    
    override var blankPKM: PK1 {
        get { PK1() }
        set {}
    }
    
    override var pkmType: PK1.Type {
        PK1.self
    }
    
    override func getPKM(from data: Data) -> PK1 {
        if data.count == sizeStored {
            return PokeList1.readFromlist(data, stringLength: stringLength)
        }
        
        return PK1(data: data)
    }
    
    override func decryptPKM(buffer: inout Data) {}

    // MARK: Party
    
    override var partyCount: Int {
        get {
            Int(buffer[offsets.party])
        }
        set {
            buffer[offsets.party] = UInt8(newValue)
        }
    }
    
    override var hasParty: Bool {
        true
    }
    
    override func getPartyOffset(slot: Int) -> Int {
        (boxCount * sizeBoxAsSingles) + (slot * sizeStored)
    }
    
    // MARK: Boxes
    
    override var boxCount: Int {
        japanese ? 8 : 12
    }
    
    override var slotPerBoxCount: Int {
        japanese ? 30 : 20
    }
    
    var currentBox: Int {
        get {
            Int(buffer[offsets.currentBoxIndex] & 0x7f)
        }
        
        set {
            buffer[offsets.currentBoxIndex] = (buffer[offsets.currentBoxIndex] & 0x80) | UInt8(newValue & 0x7f)
        }
    }
    
    var areBoxesInitialized: Bool {
        get {
            (buffer[offsets.currentBoxIndex] & 0x80) != 0
        }
        set {
            buffer[offsets.currentBoxIndex] = UInt8(currentBox) | UInt8(newValue ? 0x80 : 0)
        }
    }
    
    func getBoxRawDataOffset(index: Int) -> Int {
        if index < (boxCount / 2) {
            return 0x4000 + (index * sizeBoxList)
        }
        
        return 0x6000 + ((index - (boxCount / 2)) * sizeBoxList)
    }
    
    override func getBoxOffset(box: Int) -> Int {
        box * sizeBoxAsSingles
    }
    
    // MARK: Box Flags & Protections
    
    // MARK: Box Binaries
    
    // MARK: Pokedex
    
    // MARK: Records
    
    // MARK: Writing
    
    // MARK: Metadata
    
    override var fileExtension: String {
        ".sav"
    }

    override var shortSummary: String {
        "\(OT) (\(version)) - \(playTime)"
    }
    
    // MARK: Savedata Container Handling
    
    // MARK: Flags
    
    // MARK: From StringConvertable
}
