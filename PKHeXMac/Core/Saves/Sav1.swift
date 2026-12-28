//
//  Sav1.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

struct Sav1: SaveFile, LanguageDeviantSave {
    var buffer: Data
    
    /// Chunk of memory to store unpacked box, party, etc. data
    let reserved: Data = .init(count: 0x8000)
    
    var state: SaveFileState
    var metadata: SaveFileMetadata
    
    private var offsets: Sav1Offsets
    
    let fileExtension: String = ".sav"
    var shortSummary: String {
        "\(OT) (\(version)) - \(playTime)"
    }
    
    var isVirtualConsole: Bool {
        guard let fileName = metadata.fileName else {
            return false
        }
        
        return state.isExportable && fileName.hasPrefix("sav") && fileName.contains(".dat")
    }
    
    var japanese: Bool
    let korean: Bool = false
    var saveRevision: Int {
        japanese ? 0 : 1
    }
    
    var saveRevisionString: String {
        "\(japanese ? "-J" : "-U") \(isVirtualConsole ? "[VC]" : "[GB]")"
    }
    
    init(buffer: Data, language: LanguageID = .english, version: GameVersion = .RBY, isExportable: Bool = true) {
        self.buffer = buffer
        self.state = SaveFileState(isExportable: isExportable)
        self.metadata = SaveFileMetadata(save: nil)
        
        self.language = language.rawValue
        
        let japanese = language == .japanese
        self.japanese = japanese
        
        let offsets = japanese ? Sav1Offsets.japanese : Sav1Offsets.intl
        self.offsets = offsets
        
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
        
        self.personalTable = adjustedVersion == .yellow ? PersonalTables.yellow : PersonalTables.redBlue
        
        self.inventory = EmptyPlayerBag()
        
        self.defaultImportFlags = .all
        
        self.partyBuffer = reserved
        self.boxBuffer = reserved
        
        if areBoxesInitialized {
            for index in 0 ..< boxCount {
                if index == currentBox {
                    continue
                }
                
                let offset = getBoxRawDataOffset(box: index)
                let src = buffer[offset ..< offset + sizeBoxList]

                let unpacked = PokeList1.unpack(src, stringLength: stringLength, capacity: boxSlotCount, isParty: false)
                let boxStartOffset = index * sizeBoxAsSingles
                
                boxBuffer.replaceSubrange(boxStartOffset ..< boxStartOffset + unpacked.count, with: unpacked)
            }
        }
        
        if currentBox < boxCount {
            let src = buffer[offsets.currentBox ..< offsets.currentBox + sizeBoxList]
            let unpacked = PokeList1.unpack(src, stringLength: stringLength, capacity: boxSlotCount, isParty: false)
            let currentBoxStartOffset = currentBox * sizeBoxAsSingles
            
            boxBuffer.replaceSubrange(currentBoxStartOffset ..< currentBoxStartOffset + unpacked.count, with: unpacked)
        }
        
        let partySrc = buffer[offsets.party ..< offsets.party + sizePartyList]
        let partyUnpacked = PokeList1.unpack(partySrc, stringLength: stringLength, capacity: 6, isParty: true)
        let partyStartOffset = getPartyOffset(slot: 0)
        
        partyBuffer.replaceSubrange(partyStartOffset ..< partyStartOffset + partyUnpacked.count, with: partyUnpacked)
        
        // unpack day care
    }
    
    init(language: LanguageID, version: GameVersion = .RBY) {
        let buffer = Data(capacity: SaveSize.gen1)
        
        self.init(buffer: buffer, language: language, version: version, isExportable: false)
    }
    
    func cloneInternal() -> Sav1 {
        // implement me
        return self
    }
    
    func copyChangesFrom(save: Sav1) {
        // TOOD
    }
    
    // MARK: Metadata & Validity
    
    var miscSaveInfo: String { "" }
    var isVersionValid: Bool { true }
    var areChecksumsValid: Bool {
        // TODO:
        return true
    }
    
    var checksumInfo: String {
        areChecksumsValid ? "Checksum valid" : "Checksum invalid"
    }
    
    func setChecksums() {}
    
    // MARK: Version-specific data
    
    let personalTable: PersonalTable1
    var heldItems: [Int] { [] }
    var limits: GameValueLimit {
        GameValueLimit(maxSpecies: Legal.MaxSpeciesID_1, maxMove: Legal.MaxMoveID_1, maxItemID: Legal.MaxItemID_1, maxAbility: Legal.MaxAbilityID_1, maxBall: .none, maxIV: 15, maxEV: EffortValues.maxGens12, maxMoney: 999999, maxCoins: 9999, maxLengthOT: japanese ? 5 : 7, maxLengthNickname: japanese ? 5 : 10, maxGameVersion: .RBY, minGameVersion: .anyGame)
    }
    
    var maxStringLengthTrainer: Int {
        japanese ? 5 : 7
    }
    
    var maxStringLengthNickname: Int {
        japanese ? 5 : 10
    }
    
    // MARK: Trainer Info
    
    // TODO: implement PlayerBag1
    var inventory: EmptyPlayerBag
    
    // TODO: fix
    var playTime: PlayTime {
        get { PlayTime(playedHours: 0, playedMinutes: 0, playedSeconds: 0, playedFrames: 0, hasPlayedMax: false, secondsToStart: 0, secondsToFame: 0)
        }
        set {}
    }
    
    var money: Int {
        get {
            // TODO: read big endian
            return 0
        }
        set {
            // TODO: set big endian
        }
    }
    
    var coin: Int {
        get {
            // TODO: read big endian
            return 0
        }
        set {
            // TODO: set big endian
        }
    }
    
    var OT: String {
        get {
            getString(data: buffer.subdata(in: offsets.OT ..< offsets.OT + maxStringLengthTrainer))
        }
        set {
            // TODO: set string
        }
    }
    
    let gender: Int = 0
    var language: Int
    
    var version: GameVersion
    let generation: Int = 1
    let context: EntityContext = .gen1
    
    var ID32: Int {
        get {
            TID16
        }
        
        set {
            TID16 = newValue
        }
    }
    
    var SID16: Int {
        get {
            0
        }
        
        set {}
    }
    
    var TID16: Int {
        get {
            // TODO: read big endian
            return 0
        }
        set {
            // TODO: set big endian
        }
    }
    
    var trainerIDDisplayFormat: TrainerIDFormat {
        trainerIDFormat
    }
    
    var starter: Species {
        get {
            Species(rawValue: Int(buffer[offsets.starter])) ?? .None
        }
        set {
            buffer[offsets.starter] = UInt8(newValue.rawValue)
        }
    }
    
    var rivalStarter: Species {
        get {
            Species(rawValue: Int(buffer[offsets.starter - 2])) ?? .None
        }
        set {
            buffer[offsets.starter - 2] = UInt8(newValue.rawValue)
        }
    }
    
    // MARK: Pokedex
    
    func getIsSeen(species: Species) -> Bool {
        getDexFlag(region: offsets.dexSeen, species: species)
    }
    
    func getIsCaught(species: Species) -> Bool {
        getDexFlag(region: offsets.dexCaught, species: species)
    }
    
    mutating func setIsSeen(species: Species, isSeen: Bool) {
        setDexFlag(region: offsets.dexSeen, species: species, value: isSeen)
    }
    
    mutating func setIsCaught(species: Species, isCaught: Bool) {
        setDexFlag(region: offsets.dexCaught, species: species, value: isCaught)
    }
    
    func canSetDex(_ species: Species) -> Bool {
        if species == .None {
            return false
        }
        
        if species > limits.maxSpecies {
            return false
        }
        
        if version == .invalidGame {
            return false
        }
        
        return true
    }
    
    // MARK: Slot Writing & Storage
    
    var stringLength: Int {
        // TODO: move numbers to GB1PKM?
        japanese ? 6 : 11
    }
    
    var sizeStored: Int {
        japanese ? PokeCrypto.SIZE_1JLIST : PokeCrypto.SIZE_1ULIST
    }
    
    var sizeParty: Int {
        sizeStored
    }
    
    var sizeBoxAsSingles: Int {
        boxSlotCount * sizeStored
    }
    
    var sizeBoxList: Int {
        (((stringLength * 2) + PokeCrypto.SIZE_1STORED + 1) * boxSlotCount) + 2
    }
    
    var sizePartyList: Int {
        (((stringLength * 2) + PokeCrypto.SIZE_1PARTY + 1) * maxPartyCount) + 2
    }
    
    var blankPKM: PKMProtocol {
        PK1()
    }
    
    var defaultImportFlags: EntityImportFlags
    
    var updateSettings: EntityImportSettings {
        .fromFlags(defaultImportFlags)
    }
    
    func getPKM(data: Data) -> PKMProtocol {
        if data.count == sizeStored {
            return PokeList1.readFromlist(data, stringLength: stringLength)
        }
        return PK1(data: data)
    }
    
    func decryptPKM(data: Data) {}
    
    func isPKMPresent(data: Data) -> Bool {
        // TODO:
        // EntityDetection.isPresentGB(data)
        return true
    }
    
    func getStoredSlot(from: Data) -> PKMProtocol {
        // TODO:
        return blankPKM
    }
    
    func getBoxSlot(offset: Int) -> PKMProtocol {
        // TODO:
        return blankPKM
    }
    
    func conditionForSlot(pk: inout PKMProtocol, isParty: Bool) -> EntityWriteChanges {
        // TODO:
        return .none
    }
    
    func setPKM(pk: inout PKMProtocol, isParty: Bool) {}
    
    mutating func setDex(pk: PKMProtocol) {
        let species = pk.species
        if !canSetDex(species) {
            return
        }
        
        setIsSeen(species: species, isSeen: true)
        setIsCaught(species: species, isCaught: true)
    }
    
    mutating func setRecord(pk: PKMProtocol) {}
    
    // MARK: Party Data
    
    var partyBuffer: Data
    var partyOffset: Int {
        getPartyOffset(slot: 0)
    }
    
    let hasParty: Bool = true
    
    var partyCount: Int {
        get { Int(buffer[offsets.party]) }
        set { buffer[offsets.party] = UInt8(newValue) }
    }
    
    let maxPartyCount: Int = 6
    
    func getPartyOffset(slot: Int) -> Int {
        (boxCount * sizeBoxAsSingles) + (slot * sizeStored)
    }
    
    // MARK: Box Data
    
    var boxBuffer: Data
    var boxOffset: Int { 0 }
    let hasBox: Bool = true
    
    var boxCount: Int {
        japanese ? 8 : 12
    }
    
    var boxSlotCount: Int {
        japanese ? 30 : 20
    }
    
    var boxesUnlocked: Int {
        get { 0 }
        set {}
    }
    
    var boxFlags: [Int] {
        get { [] }
        set {}
    }
    
    var currentBox: Int {
        get {
            Int(buffer[offsets.currentBoxIndex] & 0x7f)
        }
        set {
            buffer[offsets.currentBoxIndex] = (buffer[offsets.currentBoxIndex] & 0x80) | UInt8(newValue & 0x7f)
        }
    }
    
    var boxData: [PKMProtocol] {
        // TODO:
        get { [] }
        set {}
    }
    
    func getBoxOffset(box: Int) -> Int {
        // TODO:
        return 0
    }
    
    func getBoxData(box: Int) -> [PKMProtocol] {
        // TODO:
        return [blankPKM]
    }
    
    func getBoxData(box: Int, slot: Int) -> [PKMProtocol] {
        // TODO:
        return [blankPKM]
    }
    
    var areBoxesInitialized: Bool {
        get {
            buffer[offsets.currentBoxIndex] & 0x80 != 0
        }
        set {
            buffer[offsets.currentBoxIndex] = (buffer[offsets.currentBoxIndex] & 0x7f) | (newValue ? 0x80 : 0x0)
        }
    }
    
    private func getBoxRawDataOffset(box: Int) -> Int {
        if boxOffset < boxCount / 2 {
            return 0x4000 + (boxOffset * sizeBoxList)
        }
        
        return 0x6000 + ((boxOffset - (boxCount / 2)) * sizeBoxList)
    }
    
    // MARK: Flags
    
    func getDexFlag(region: Int, species: Species) -> Bool {
        let bit = species.rawValue - 1
        let offset = bit >> 3
        return getFlag(offset: region + offset, bitIndex: bit & 7)
    }
    
    mutating func setDexFlag(region: Int, species: Species, value: Bool) {
        let bit = species.rawValue - 1
        let offset = bit >> 3
        setFlag(offset: region + offset, bitIndex: bit & 7, value: value)
    }
    
    // MARK: String Conversion

    func getString(data: Data) -> String {
        StringConverter1.getString(data, isJapanese: japanese)
    }
    
    func loadString(data: Data, text: inout [Character]) -> Int {
        let (chars, count) = StringConverter1.loadString(data, isJapanese: japanese)
        
        text = chars
        return count
    }
    
    func setString(data: Data, text: [Character], length: Int, option: StringConverterOption) {
        // implement me
    }
}
