//
//  PK1.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/20/26.
//

import Foundation

struct PK1: PKMProtocol, PersonalType {
    let uuid: UUID = .init()
    var id: String {
        uuid.uuidString
    }
    
    var abilityNumber: Int
    
    let format: Int
    
    init() {
        buffer = Data(count: 0)
        format = 0
        abilityNumber = 0
        sizeParty = 0
        sizeStored = 0
        personalInfo = PersonalInfo1(data: [])
        isChecksumValid = true
        valid = true
        nicknameTrash = []
        originalTrainerTrash = []
        context = .gen1
        version = .RBY
        trainerIDDisplayFormat = .none
        gender = 0
        ability = .None
        exp = 0
        originalTrainerName = ""
        originalTrainerGender = 0
        ball = .none
        metLevel = 1
        encryptionConstant = 0
        PID = 0
        language = 0
        TSV = 0
        PSV = 0
        form = 0
        statLevel = 1
        statHPMax = 1
        statHPCurrent = 1
        statATK = 0
        statDEF = 0
        statSPA = 0
        statSPD = 0
        statSPE = 0
        stats = [0]
        move1 = .None
        move2 = .None
        move3 = .None
        move4 = .None
        move1PP = 1
        move2PP = 1
        move3PP = 1
        move4PP = 1
        move1PPUps = 0
        move2PPUps = 0
        move3PPUps = 0
        move4PPUps = 0
        gvHP = 0
        gvATK = 0
        gvDEF = 0
        gvSPA = 0
        gvSPD = 0
        gvSPE = 0
        ID32 = 0
        SID16 = 0
        TID16 = 0
        metLocation = 0
        isEgg = false
        eggLocation = 0
        eggMetDate = Date()
        nickname = ""
        isNicknamed = false
        limits = GameValueLimit(maxSpecies: .Mew, maxMove: .Absorb, maxItemID: 0, maxAbility: .None, maxBall: .none, maxIV: 0, maxEV: 0, maxMoney: 0, maxCoins: 0, maxLengthOT: 0, maxLengthNickname: 0, maxGameVersion: .RBY, minGameVersion: .anyGame)
        
        fatefulEncounter = false
        nature = .adamant
        evHP = 0
        evATK = 0
        evDEF = 0
        evSPA = 0
        evSPD = 0
        evSPE = 0
        maxEV = 0
        ivHP = 0
        ivATK = 0
        ivDEF = 0
        ivSPA = 0
        ivSPD = 0
        ivSPE = 0
        maxIV = 0
        generation = 1
    }
    
    let sizeParty: Int
    
    let sizeStored: Int
    
    let personalInfo: PersonalInfo1
    
    var buffer: Data
    
    init(data: Data) {
        self.init()
        buffer = Data(data)
    }
    
    init(size: Int) {
        self.init(data: Data(count: size))
    }
    
    init(data: Data, trainerData: Data, nicknameData: Data) {
        self.init(data: data)
        
        buffer.replaceSubrange(0 ..< data.count, with: data)
        // copy trainerData to originalTrainerTrash
        // copy nicknameData to nicknameTrash
    }
    
    func encrypt() -> [UInt8] {
        // TODO:
        return []
    }
    
    let isChecksumValid: Bool
    
    func updateChecksum() {
        // TODO:
    }
    
    var valid: Bool
    
    let nicknameTrash: [UInt8]
    
    let originalTrainerTrash: [UInt8]
    
    let context: EntityContext
    
    var version: GameVersion
    
    let trainerIDDisplayFormat: TrainerIDFormat
    
    var gender: Int
    
    var ability: Ability
    
    var exp: Int
    
    var originalTrainerName: String
    
    var originalTrainerGender: Int
    
    var ball: Ball
    
    var metLevel: Int
    
    var encryptionConstant: UInt
    
    var PID: Int
    
    var language: Int
    
    let TSV: UInt
    
    let PSV: UInt
    
    func writeEncryptedDataParty(to: inout Data) {
        // TODO:
    }
    
    func writeEncryptedDataPartyRaw(to: inout Data) {
        // TODO:
    }
    
    func writeEncryptedDataBox(to: inout Data) {
        // TODO:
    }
    
    func writeEncryptedDataBoxRaw(to: inout Data) {
        // TODO:
    }
    
    func writeEncryptedDataStored(to: inout Data) {
        // TODO:
    }
    
    func writeEncryptedDataStoredRaw(to: inout Data) {
        // TODO:
    }
    
    var form: Int
    
    var statLevel: Int
    
    var statHPMax: Int
    
    var statHPCurrent: Int
    
    var statATK: Int
    
    var statDEF: Int
    
    var statSPE: Int
    
    var statSPA: Int
    
    var statSPD: Int
    
    var stats: [Int]
    
    var move1: Move
    
    var move2: Move
    
    var move3: Move
    
    var move4: Move
    
    var move1PP: Int
    
    var move2PP: Int
    
    var move3PP: Int
    
    var move4PP: Int
    
    var move1PPUps: Int
    
    var move2PPUps: Int
    
    var move3PPUps: Int
    
    var move4PPUps: Int
    
    var gvHP: UInt8
    
    var gvATK: UInt8
    
    var gvDEF: UInt8
    
    var gvSPE: UInt8
    
    var gvSPA: UInt8
    
    var gvSPD: UInt8
    
    var ID32: Int
    
    var SID16: Int
    
    var metLocation: UInt16
    
    var isEgg: Bool
    
    var eggLocation: UInt16
    
    var eggMetDate: Date
    
    let nickname: String
    
    let isNicknamed: Bool
    
    let limits: GameValueLimit
    
    var fatefulEncounter: Bool
    
    var nature: Nature
    
    var evHP: Int
    
    var evATK: Int
    
    var evDEF: Int
    
    var evSPE: Int
    
    var evSPA: Int
    
    var evSPD: Int
    
    let maxEV: Int
    
    var ivHP: Int
    
    var ivATK: Int
    
    var ivDEF: Int
    
    var ivSPE: Int
    
    var ivSPA: Int
    
    var ivSPD: Int
    
    let maxIV: Int
    
    var TID16: Int
    
    let generation: Int
    
    // MARK: Stored Attributes
    
    var speciesInternal: Int {
        get {
            Int(buffer[0])
        }
        set {
            buffer[0] = UInt8(newValue)
        }
    }
    
    var species: Species {
        get {
            Species(intValue: SpeciesConverter.getNational1(raw: speciesInternal))
        }
        set {
            let internalId = SpeciesConverter.getInternal1(species: newValue.rawValue)
            if speciesInternal == internalId {
                return
            }
            
            let personalInfo = PersonalTables.redBlue[newValue.rawValue]
            setTypes(personalInfo)
            
            catchRate = personalInfo.catchRate
        }
    }
    
    var type1: Int {
        get {
            Int(buffer[5])
        }
        set {
            buffer[5] = UInt8(newValue)
        }
    }
    
    var type2: Int {
        get {
            Int(buffer[6])
        }
        set {
            buffer[6] = UInt8(newValue)
        }
    }
    
    var catchRate: Int {
        get {
            Int(buffer[7])
        }
        set {
            buffer[7] = UInt8(newValue)
        }
    }
    
    mutating func setTypes(_ personalInfo: PersonalInfo1) {
        type1 = personalInfo.type1
        type2 = personalInfo.type2
    }
    
    static func isCatchRatePreEvolutionRate(base: Species, final: Species, rate: Int) -> Bool {
        for index in base.rawValue ... final.rawValue {
            if rate == PersonalTables.redBlue[index].catchRate || rate == PersonalTables.yellow[index].catchRate {
                return true
            }
        }
        return false
    }
    
    static func isValidCatchRateAnyPreEvo(species: Species, rate: Int) -> Bool {
        if ItemConverter.isCatchRateHeldItem(rate: rate) {
            return true
        }
        
        if species == .Pikachu && rate == 0xA3 { // Light Ball (starter)
            return true
        }
        
        let stage = PersonalInfo1.getEvolutionState(species: species)
        let baby = Species(intValue: species.rawValue - stage)
        
        return isCatchRatePreEvolutionRate(base: baby, final: species, rate: rate)
    }
}
