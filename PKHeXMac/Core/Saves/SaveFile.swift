//
//  SaveFile.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

protocol SaveFile: TrainerInfo, GameValueLimitable, StringConvertable {
    associatedtype Bag: PlayerBag
    associatedtype Table: PersonalTable
    associatedtype Save: SaveFile

    var buffer: Data { get set }
    var state: SaveFileState { get set }
    var metadata: SaveFileMetadata { get set }

    var fileExtension: String { get }
    var shortSummary: String { get }

    func cloneInternal() -> Save
    func copyChangesFrom(save: Save)

    // MARK: Metadata & Validity

    var miscSaveInfo: String { get }
    var isVersionValid: Bool { get }
    var areChecksumsValid: Bool { get }
    var checksumInfo: String { get }
    func setChecksums()

    // MARK: Version-specific data

    var personalTable: Table { get }
    var heldItems: [Int] { get }

    // MARK: Trainer Info

    var inventory: Bag { get set }
    var money: Int { get set }
    var playTime: PlayTime { get set }

    // MARK: Pokedex

    func getIsSeen(species: Species) -> Bool
    func getIsCaught(species: Species) -> Bool
    mutating func setIsSeen(species: Species, isSeen: Bool)
    mutating func setIsCaught(species: Species, isCaught: Bool)

    // MARK: Slot Writing & Storage

    var sizeStored: Int { get }
    var sizeParty: Int { get }
    var sizeBoxSlot: Int { get }
    var sizePartySlot: Int { get }

    var blankPKM: PKMProtocol { get }

    /// Default import flags applied whenever a slot write uses the default `EntityImportSettings`
    var defaultImportFlags: EntityImportFlags { get set }

    /// Snapshot of ``defaultImportFlags`` expressed as explicit `EntityImportSettings`
    var updateSettings: EntityImportSettings { get }

    func getPKM(data: Data) -> PKMProtocol
    func decryptPKM(data: Data)
    func getDecryptedPKM(data: Data) -> PKMProtocol
    func isPKMPresent(data: Data) -> Bool

    func getStoredSlot(from: Data) -> PKMProtocol
    func getBoxSlot(offset: Int) -> PKMProtocol

    /// Applies in-game storage slot conditioning rules for `pk` entering a party or box slot.
    /// - remark: Only invoked when ``EntityImportFlags/condition`` active.
    func conditionForSlot(pk: inout PKMProtocol, isParty: Bool) -> EntityWriteChanges

    func setPKM(pk: inout PKMProtocol, isParty: Bool)
    mutating func setDex(pk: PKMProtocol)
    mutating func setRecord(pk: PKMProtocol)

    /// Serializes `pk` into a party slot span. When `isRaw`, writes verbatim without refreshing checksum
    func writeSlotParty(pk: PKMProtocol, destination: inout Data, isRaw: Bool)

    /// Serializes `pk` into a stored slot span. When `isRaw`, writes verbatim without refreshing checksum
    func writeSlotStored(pk: PKMProtocol, destination: inout Data, isRaw: Bool)

    /// Serializes `pk` into a box slot span. When `isRaw`, writes verbatim without refreshing checksum
    func writeSlotBox(pk: PKMProtocol, destination: inout Data, isRaw: Bool)

    // MARK: Party Data

    var partyBuffer: Data { get set }
    /// - remark: Originally `party`
    var partyOffset: Int { get }
    var hasParty: Bool { get }
    var partyCount: Int { get set }
    var maxPartyCount: Int { get }
    /// - remark: Originally `PartyData`
    var partyPKM: [PKMProtocol] { get set }

    func getPartyOffset(slot: Int) -> Int

    /// Writes `pk` to the party slot at `index` according to `settings`, returning bitflags describing any automatic
    /// modifications that were applied
    mutating func setPartySlotAtIndex(pk: inout PKMProtocol, index: Int, settings: EntityImportSettings) -> EntityWriteChanges

    // MARK: Box Data

    var boxBuffer: Data { get set }
    /// - remark: Originally `box`
    var boxOffset: Int { get }
    var hasBox: Bool { get }
    var boxCount: Int { get }
    var boxSlotCount: Int { get }

    var boxesUnlocked: Int { get set }
    var boxFlags: [Int] { get set }
    var currentBox: Int { get set }
    var boxData: [PKMProtocol] { get set }

    func getBoxOffset(box: Int) -> Int
    func getBoxData(box: Int) -> [PKMProtocol]
    func getBoxData(box: Int, slot: Int) -> [PKMProtocol]

    // MARK: Flags

    func getFlag(offset: Int, bitIndex: Int) -> Bool
    mutating func setFlag(offset: Int, bitIndex: Int, value: Bool)
}

extension SaveFile {
    var pkmExtensions: [String] {
        EntityFileExtension.getExtensionsAtOrBelow(threshold: generation)
    }

    func clone() -> Save {
        var save = cloneInternal()
        save.metadata = metadata.cloneInternal(saveFile: save)

        return save
    }

    // MARK: General Functions

    func getFinalData() -> Data {
        setChecksums()
        return buffer
    }

    func write(setting: BinaryExportSetting) -> Data {
        metadata.finalize(data: getFinalData(), setting: setting)
    }

    // MARK: Metadata & Limits

    var miscSaveInfo: String { "" }
    var isVersionValid: Bool { true }

    // MARK: Container handling

    mutating func setData(input: [UInt8], offset: Int) {
        buffer.replaceSubrange(offset..., with: input)
        state.isEdited = true
    }

    // MARK: Player Info

    var slotClount: Int {
        boxSlotCount * boxCount
    }

    // MARK: Slot Writing & Storage

    var sizeBoxSlot: Int { sizeStored }
    var sizePartySlot: Int { sizeParty }

    var defaultImportFlags: EntityImportFlags {
        .all
    }

    var updateSettings: EntityImportSettings {
        EntityImportSettings.fromFlags(defaultImportFlags)
    }

    func getDecryptedPKM(data: Data) -> PKMProtocol {
        decryptPKM(data: data)
        return getPKM(data: data)
    }

    static func healPPForBox(pk: inout PKMProtocol) -> EntityWriteChanges {
        if pk.species == .None || pk.isEgg {
            return .none
        }

        let originalPP = [pk.move1PP, pk.move2PP, pk.move3PP, pk.move4PP]
        pk.healPP()

        if !originalPP.elementsEqual([pk.move1PP, pk.move2PP, pk.move3PP, pk.move4PP]) {
            return .ppHealed
        }
        return .none
    }

    mutating func applyWriteFlags(pk: inout PKMProtocol, isParty: Bool, flags: EntityImportFlags) -> EntityWriteChanges {
        if pk.species == .None || flags == .none {
            return .none
        }

        var changes: EntityWriteChanges = .none

        if !flags.intersection(.adapt).isEmpty {
            setPKM(pk: &pk, isParty: isParty)
            changes.formUnion(.adaptedToSave)
        }

        if !flags.intersection(.condition).isEmpty {
            changes.formUnion(conditionForSlot(pk: &pk, isParty: isParty))
        }

        if !flags.intersection(.dex).isEmpty {
            setDex(pk: pk)
            changes.formUnion(.pokedexUpdated)
        }

        if !flags.intersection(.records).isEmpty {
            setRecord(pk: pk)
            changes.formUnion(.recordsUpdated)
        }

        return changes
    }

    func adaptToSaveFile(pk: inout PKMProtocol, isParty: Bool = true, option: EntityImportOption = .useDefault) {
        let shouldAdapt = switch option {
        case .enable:
            true
        case .disable:
            false
        default:
            !defaultImportFlags.intersection(.adapt).isEmpty
        }

        if shouldAdapt {
            setPKM(pk: &pk, isParty: isParty)
        }
    }

    func writeSlotParty(pk: PKMProtocol, destination: inout Data, isRaw: Bool = false) {
        if isRaw {
            pk.writeEncryptedDataPartyRaw(to: &destination)
        } else {
            pk.writeEncryptedDataParty(to: &destination)
        }
    }

    func writeSlotStored(pk: PKMProtocol, destination: inout Data, isRaw: Bool = false) {
        if isRaw {
            pk.writeEncryptedDataStoredRaw(to: &destination)
        } else {
            pk.writeEncryptedDataStored(to: &destination)
        }
    }

    func writeSlotBox(pk: PKMProtocol, destination: inout Data, isRaw: Bool = false) {
        writeSlotStored(pk: pk, destination: &destination, isRaw: isRaw)
    }

    mutating func writeEntityToSlot(pk: inout PKMProtocol, data: inout Data, kind: SlotWriteKind, isParty: Bool, settings: EntityImportSettings) -> EntityWriteChanges {
        // TODO: check that PKM is correct type for save file?

        let flags = settings.resolve(defaults: defaultImportFlags)
        var changes = applyWriteFlags(pk: &pk, isParty: isParty, flags: flags)
        let shouldRefreshChecksum = !flags.intersection(.checksum).isEmpty
        let wasInvalid = shouldRefreshChecksum && !pk.isChecksumValid

        switch kind {
        case .party:
            writeSlotParty(pk: pk, destination: &data, isRaw: !shouldRefreshChecksum)
        case .box:
            writeSlotBox(pk: pk, destination: &data, isRaw: !shouldRefreshChecksum)
        default:
            writeSlotStored(pk: pk, destination: &data, isRaw: !shouldRefreshChecksum)
        }

        if wasInvalid {
            changes.formUnion(.checksumRefreshed)
        }

        state.isEdited = true
        return changes
    }

    // MARK: Party Data

    var hasParty: Bool { partyOffset > -1 }
    var maxPartyCount: Int { 6 }
    var partyPKM: [PKMProtocol] {
        get {
            let count = min(partyCount, maxPartyCount)
            return Array((0 ..< count).map { getPartySlot(index: $0) })
        }
        set {
            setPartyData(pks: newValue, settings: updateSettings)
        }
    }

    /// Gets the exact raw byte slice for the party slot at `index`, including any slot-adjacent footer bytes
    /// - remark: Originally `getPartySlotSpan`
    func getPartySlotBuffer(index: Int) -> Data {
        let offset = getPartyOffset(slot: index)

        return partyBuffer[offset ..< offset + sizePartySlot]
    }

    /// - remark: Originally `getPartySpan`
    func getPartyBuffer(index: Int) -> Data {
        partyBuffer[getPartyOffset(slot: index)...]
    }

    mutating func setPartySlotBuffer(newData: Data, index: Int) {
        let offset = getPartyOffset(slot: index)

        partyBuffer.replaceSubrange(offset ..< offset + sizePartySlot, with: newData)
    }

    mutating func setPartyBuffer(newData: Data, index: Int) {
        partyBuffer.replaceSubrange(getPartyOffset(slot: index)..., with: newData)
    }

    mutating func setPartyData(pks: [PKMProtocol], settings: EntityImportSettings) {
        if pks.count > maxPartyCount {
            fatalError("Expected 0-6, got \(pks.count)")
        }

        // party must be front-loaded, so will track what we actually set so the rest can be blanked out
        var counter = 0
        for var item in pks {
            if item.species != .None {
                _ = setPartySlotAtIndex(pk: &item, index: counter, settings: settings)
                counter += 1
            }
        }

        partyCount = counter

        for index in counter ..< maxPartyCount {
//            _ = setPartySlotAtIndex(pk: &blankPKM, index: index, settings: .verbatim)
        }
    }

    func getPartySlot(data: Data) -> PKMProtocol {
        getDecryptedPKM(data: data.prefix(sizeParty))
    }

    func getPartySlot(index: Int) -> PKMProtocol {
        getPartySlot(data: getPartyBuffer(index: index))
    }

    /// Copies the raw at-rest bytes for the party slot at `index` to a `destination` buffer.
    /// - remark: Originally `GetPartySlotRaw`
    func copyPartySlotRaw(index: Int, destination: inout Data) {
        guard index <= maxPartyCount else {
            fatalError("Party index must be less than \(maxPartyCount)")
        }

        let source = getPartySlotBuffer(index: index)
        destination.replaceSubrange(0 ..< source.count, with: source)
    }

    /// Writes raw at-rest bytes directly into the party slot at `index` without adaptation, conditioning, etc.
    mutating func setPartySlotRaw(source: Data, index: Int, updatePartyCount: Bool = true) {
        guard index <= maxPartyCount else {
            fatalError("Party index must be less than \(maxPartyCount)")
        }

        let slice = source[...sizePartySlot]
        setPartySlotBuffer(newData: slice, index: index)

        if updatePartyCount {
            if isPKMPresent(data: slice) {
                if partyCount <= index {
                    partyCount = index + 1
                }
            } else if partyCount > index {
                partyCount = index
            }
        }

        state.isEdited = true
    }

    /// Captures a lossless raw snapshot of all party slots and the current party count.
    /// - remark: Originally `CapturePartyRaw`
    func getPartyRawSnapshot() -> (Data, Int) {
        var buffer = Data(capacity: maxPartyCount * sizePartySlot)

        for index in 0 ..< maxPartyCount {
            buffer.append(getPartySlotBuffer(index: index))
        }
        return (buffer, partyCount)
    }

    /// Restores a raw snapshot without running adapation, conditioning, etc.
    /// - remark: Originally `RestorePartyRaw`
    mutating func restorePartyRawFromSnapshot(slots: Data, count: Int) {
        guard slots.count < maxPartyCount * sizePartySlot else {
            fatalError("Raw slots Data exceeded size of party buffer")
        }

        for index in 0 ..< maxPartyCount {
            let sliceOffset = index * sizePartySlot
            let slice = slots[sliceOffset ..< sliceOffset + sizePartySlot]
            setPartySlotBuffer(newData: slice, index: index)
        }

        partyCount = count
        state.isEdited = true
    }

    /// Swaps two occupied party slots at the byte level with other modification
    mutating func swapPartySlots(slot1: Int, slot2: Int) -> Bool {
        guard hasParty else {
            return false
        }

        guard slot1 < partyCount && slot2 < partyCount && slot1 != slot2 else {
            return false
        }

        let slot1OriginalBuffer = getPartySlotBuffer(index: slot1)
        let slot2OriginalBuffer = getPartySlotBuffer(index: slot2)

        setPartySlotBuffer(newData: slot2OriginalBuffer, index: slot1)
        setPartySlotBuffer(newData: slot1OriginalBuffer, index: slot2)

        state.isEdited = true
        return true
    }

    /// Reorders an occupied party slot to `destination` (clamped to the occupied party range) by shifting slot bytes verbatim
    mutating func movePartySlot(source: Int, destination: Int) -> Bool {
        guard hasParty else {
            return false
        }

        guard source < partyCount && destination < partyCount else {
            return false
        }

        let target = min(destination, maxPartyCount)
        guard source != target else {
            return true
        }

        let sourceBuffer = getPartySlotBuffer(index: source)

        if source < destination {
            for index in source ..< destination {
                setPartySlotBuffer(newData: getPartySlotBuffer(index: index + 1), index: index)
            }
        } else {
            for index in stride(from: source, to: destination, by: -1) {
                setPartySlotBuffer(newData: getPartySlotBuffer(index: index - 1), index: index)
            }
        }

        setPartySlotBuffer(newData: sourceBuffer, index: target)
        state.isEdited = true
        return true
    }

    mutating func setSlotFormatParty(pk: inout PKMProtocol, data: inout Data, settings: EntityImportSettings) -> EntityWriteChanges {
        writeEntityToSlot(pk: &pk, data: &data, kind: .party, isParty: true, settings: settings)
    }

    mutating func setPartySlotAtIndex(pk: inout PKMProtocol, index: Int, settings: EntityImportSettings) -> EntityWriteChanges {
        if index > maxPartyCount - 1 {
            fatalError("Cannot set party slot outside of max party size")
        }

        let currentCount = partyCount
        if pk.species != .None {
            if currentCount <= index {
                partyCount = index + 1
            }
        } else if currentCount > index {
            partyCount = index
        }

        // TODO: need to rework how all this gets passed around, getPartyBuffer is immutable
//        setSlotFormatParty(pk: &pk, data: &getPartyBuffer(index: index), settings: settings)
        return .none
    }

    mutating func deletePartySlot(index: Int) {
        let newCount = partyCount - 1
        if index > newCount {
            return
        }

        // shift remaining party slots down verbatim
        for i in index + 1 ... newCount {
            setPartySlotBuffer(newData: getPartySlotBuffer(index: i), index: i - 1)
        }

//        _ = setPartySlotAtIndex(pk: &blankPKM, index: index, settings: .verbatim)
    }

    func isPartyAllEggs(except: Int = -1) -> Bool {
        if !hasParty {
            return false
        }

        for index in 0 ..< maxPartyCount {
            if index == except {
                continue
            }

            if isPartySlotNotEggOrEmpty(index: index) {
                return false
            }
        }

        return true
    }

    func isPartySlotNotEggOrEmpty(index: Int) -> Bool {
        let slot = getPartySlot(index: index)
        return !slot.isEgg && slot.species != .None
    }

    // MARK: Box data

    // MARK: Flags

    func getFlag(offset: Int, bitIndex: Int) -> Bool {
        FlagUtil.getFlag(data: buffer, offset: offset, bitIndex: bitIndex)
    }

    mutating func setFlag(offset: Int, bitIndex: Int, value: Bool) {
        FlagUtil.setFlag(data: &buffer, offset: offset, bitIndex: bitIndex, value: value)
        state.isEdited = true
    }
}
