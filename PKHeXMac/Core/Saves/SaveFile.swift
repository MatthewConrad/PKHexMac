//
//  SaveFile.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/13/26.
//

import Foundation

protocol SaveFileDetails {
    associatedtype Personal: PersonalTable
    associatedtype Bag: PlayerBag

    var personalTable: Personal { get }

    var inventory: Bag { get set }
}

class SaveFile<Pk: PKMProtocol>: TrainerInfo, GameValueLimitable, StringConvertable {
    var buffer: Data

    var state: SaveFileState
    var metadata: SaveFileMetadata<Pk>

    var limits: GameValueLimit

    init(buffer: Data, isExportable: Bool = true) {
        self.buffer = buffer
        state = SaveFileState(isExportable: isExportable)
        metadata = SaveFileMetadata(save: nil)

        limits = GameValueLimit(maxSpecies: .None, maxMove: .None, maxItemID: 0, maxAbility: .None, maxBall: .none, maxIV: 31, maxEV: 0, maxMoney: 9999999, maxCoins: 9999, maxLengthOT: 0, maxLengthNickname: 0, maxGameVersion: .unknown, minGameVersion: .unknown)
    }

    convenience init(size: Int) {
        self.init(buffer: Data(count: size), isExportable: false)
    }

    var pkmExtensions: [String] {
        EntityFileExtension.getExtensionsAtOrBelow(threshold: generation)
    }

    // MARK: From TrainerInfo

    var OT: String = TrainerName.programINT
    var gender: Gender = .male
    var language: LanguageID = .hacked
    var version: GameVersion = .anyGame
    var context: EntityContext = .none
    var generation: Int { 0 }

    var ID32: Int = -1
    /// 16-bit secret id (0-65535)
    var SID16: Int = -1
    var TID16: Int = -1
    var trainerIDDisplayFormat: TrainerIDFormat {
        trainerIDFormat
    }

    // MARK: Other Player Info

    var heldItems: [Int] {
        []
    }

    var money: Int = 0
    var playTime: PlayTime = .init(playedHours: 0, playedMinutes: 0, playedSeconds: 0, playedFrames: 0, hasPlayedMax: false, secondsToStart: 0, secondsToFame: 0)

    var playTimeString: String {
        "\(playTime.playedHours):\(String(format: "%02d", playTime.playedMinutes)):\(String(format: "%02d", playTime.playedSeconds))"
    }

    // MARK: General PKM/Slot Storage

    var sizeParty: Int {
        0
    }

    var sizeStored: Int {
        0
    }

    var sizePartySlot: Int {
        sizeParty
    }

    var sizeBoxSlot: Int {
        sizeStored
    }

    var pkmType: Pk.Type {
        fatalError("Must be implemented by subclass.")
    }

    var blankPKM: Pk {
        get { fatalError("Must be implemented by subclass.") }
        set {}
    }

    func getPKM(from data: Data) -> Pk {
        fatalError("Must be implemented by subclass.")
    }

    func decryptPKM(buffer: inout Data) {
        fatalError("Must be implemented by subclass.")
    }

    func getDecryptedPKM(from: inout Data) -> Pk {
        decryptPKM(buffer: &from)
        return getPKM(from: from)
    }

    /// - remark: Originally `SetPKM`.
    func updatePKM(pk: inout Pk, isParty: Bool = false) {}

    func isPKMPresent(in: Data) -> Bool {
        // TODO: EntityDetection.isPresent
        return true
    }

    /// Serializes a ``PKMProtocol`` for a Party slot into a `Data` object. When `isRaw` is true, writes verbatim without refreshing the checksum.
    /// - remark: Originally `WriteSlotParty`
    func writePKMForParty(_ pk: inout Pk, to: inout Data, isRaw: Bool = false) {
        if isRaw {
            pk.writeEncryptedDataPartyRaw(to: &to)
        } else {
            pk.writeEncryptedDataParty(to: &to)
        }
    }

    /// Serializes a ``PKMProtocol`` for a Party slot into a `Data` object. When `isRaw` is true, writes verbatim without refreshing the checksum.
    /// - remark: Originally `WriteSlotStored`; also supplants `WriteSlotBox`.
    func writePKMForBox(_ pk: inout Pk, to: inout Data, isRaw: Bool = false) {
        if isRaw {
            pk.writeEncryptedDataStoredRaw(to: &to)
        } else {
            pk.writeEncryptedDataStored(to: &to)
        }
    }

    func writePKM(_ pk: inout Pk, to: inout Data, writeKind: SlotWriteKind, isParty: Bool, settings: EntityImportSettings) -> EntityWriteChanges {
        guard type(of: pk) != pkmType else {
            fatalError("PKM Format must be \(pkmType) when updating for this Save file.")
        }

        let flags = settings.resolve(defaults: .defaultFlags)
        var changes = applyWriteFlags(pk: &pk, isParty: isParty, flags: flags)

        let didRefreshChecksum = !flags.intersection(.checksum).isEmpty
        let wasInvalid = didRefreshChecksum && !pk.isChecksumValid

        if writeKind == .party {
            writePKMForParty(&pk, to: &to, isRaw: !didRefreshChecksum)
        } else {
            writePKMForBox(&pk, to: &to, isRaw: !didRefreshChecksum)
        }

        if wasInvalid {
            changes.formUnion(.checksumRefreshed)
        }

        state.isEdited = true
        return changes
    }

    /// Applies in-game storage slot conditioning rules for a ``PKMProtocol`` entering a party/box slot,
    /// such as healing PP on box deposit or reverting box-incompatible forms.
    /// - remark: Only invoked when ``EntityImportFlags/condition`` is active; any verbatim writes skip this.
    func conditionForSlot(pk: inout Pk, isParty: Bool) -> EntityWriteChanges {
        if !isParty || pk.arePartyStatsPresent {
            return .none
        }

        pk.resetPartyStats()
        return .partyStatsReset
    }

    /// Restores move PP to maximum.
    func healPPForBox(pk: inout Pk) -> EntityWriteChanges {
        if pk.species == .None || pk.isEgg {
            return .none
        }

        let originalPPs = pk.getMovePPs()

        pk.healPP()

        if pk.getMovePPs() != originalPPs {
            return .ppHealed
        }

        return .none
    }

    func applyWriteFlags(pk: inout Pk, isParty: Bool, flags: EntityImportFlags) -> EntityWriteChanges {
        if pk.species == .None || flags == .none {
            return .none
        }

        var changes: EntityWriteChanges = .none

        if !flags.intersection(.adapt).isEmpty {
            updatePKM(pk: &pk, isParty: isParty)
            changes.formUnion(.adaptedToSave)
        }

        if !flags.intersection(.condition).isEmpty {
            changes.formUnion(conditionForSlot(pk: &pk, isParty: isParty))
        }

        if !flags.intersection(.dex).isEmpty {
            updateDex(for: pk)
            changes.formUnion(.pokedexUpdated)
        }

        if !flags.intersection(.records).isEmpty {
            updateDex(for: pk)
            changes.formUnion(.recordsUpdated)
        }

        return changes
    }

    /// Conditions a ``PKMProtocol`` for this save file as if it was traded to it.
    func adaptToSaveFile(pk: inout Pk, isParty: Bool = true, option: EntityImportOption = .useDefault) {
        let shouldAdapt = switch option {
        case .enable:
            true
        case .disable:
            false
        default:
            !EntityImportFlags.defaultFlags.intersection(.adapt).isEmpty
        }

        if shouldAdapt {
            updatePKM(pk: &pk, isParty: isParty)
        }
    }

    // MARK: Party

    var partyCount: Int = 0
    var partyOffset: Int = 0
    var hasParty: Bool {
        partyOffset > -1
    }

    var maxPartyCount: Int {
        6
    }

    var partyPKM: [Pk] {
        get { var pkm: [Pk] = []

            for index in 0 ..< min(partyCount, maxPartyCount) {
                pkm.append(getPartySlot(index: index))
            }
            return pkm
        }
        set {
            guard newValue.count <= maxPartyCount else {
                fatalError("Cannot set more than \(maxPartyCount) PKM.")
            }

            let actualPKM = newValue.filter { $0.species != .None }
            partyCount = actualPKM.count

            for index in 0 ..< maxPartyCount {
                var (pkm, settings) = index < partyCount ? (actualPKM[index], .defaultSettings) : (blankPKM, EntityImportSettings.verbatim)

                _ = setPartySlot(pk: &pkm, index: index, settings: settings)
            }
        }
    }

    /// Local memory storage for the party.
    var partyBuffer: Data = .init(count: 0)

    func getPartyOffset(slot: Int) -> Int {
        fatalError("Must be implemented by subclass.")
    }

    func getPartyBuffer(index: Int) -> Data {
        let slice = partyBuffer[getPartyOffset(slot: index)...]
        return slice
    }

    /// Gets a copy of the exact `Data` for the party slot at `index`, including any slot-adjacent footer bytes.
    /// - remark: Originally `GetPartySlotSpan`
    func getPartySlotBuffer(index: Int) -> Data {
        let offset = getPartyOffset(slot: index) + partyBuffer.startIndex
        return partyBuffer[offset ..< (offset + sizePartySlot)]
    }

    func getPartySlot(buffer: Data) -> Pk {
        var slice = buffer.prefix(sizeParty)
        return getDecryptedPKM(from: &slice)
    }

    func getPartySlot(index: Int) -> Pk {
        getPartySlot(buffer: getPartyBuffer(index: index))
    }

    func setPartySlot(pk: inout Pk, to: inout Data, settings: EntityImportSettings = .defaultSettings) -> EntityWriteChanges {
        writePKM(&pk, to: &to, writeKind: .party, isParty: true, settings: settings)
    }

    func setPartySlot(pk: inout Pk, index: Int, settings: EntityImportSettings = .defaultSettings) -> EntityWriteChanges {
        guard index < maxPartyCount else {
            fatalError("Cannot set Party slot outside of max party count.")
        }

        if pk.species != .None && partyCount <= index {
            partyCount = index + 1
        } else if partyCount > index {
            partyCount = index
        }

        var slotBufferCopy = getPartySlotBuffer(index: index)
        let changes = setPartySlot(pk: &pk, to: &slotBufferCopy, settings: settings)

        let offset = getPartyOffset(slot: index) + partyBuffer.startIndex

        partyBuffer.replaceSubrange(offset ..< (offset + slotBufferCopy.count), with: slotBufferCopy)

        return changes
    }

    /// Copies the raw bytes for the party slot at `index` into a destination `Data`.
    /// - remark: Originally `GetPartySlotRaw`.
    func copyPartySlotRaw(index: Int, to data: inout Data) {
        guard index < maxPartyCount else {
            fatalError("Cannot copy Party slot outside of max party count.")
        }

        let slotBuffer = getPartySlotBuffer(index: index)
        data.replaceSubrange(data.startIndex ..< (data.startIndex + slotBuffer.count), with: slotBuffer)
    }

    /// Updates a party slot directly from a `Data` buffer, without entity adaptation, conditioning, etc.
    func setPartySlotRaw(from: Data, index: Int, shouldUpdateCount: Bool = true) {
        guard index < maxPartyCount else {
            fatalError("Cannot set Party slot outside of max party count.")
        }

        let slice = from[from.startIndex ..< (from.startIndex + sizePartySlot)]

        let offset = getPartyOffset(slot: index) + partyBuffer.startIndex
        partyBuffer.replaceSubrange(offset ..< (offset + slice.count), with: slice)

        if shouldUpdateCount {
            if isPKMPresent(in: slice) && partyCount <= index {
                partyCount = index + 1
            } else if partyCount > index {
                partyCount = index
            }
        }

        state.isEdited = true
    }

    /// Captures a lossless raw spanshot of all 6 party slots and the current party count.
    func capturePartyRaw() -> (Data, Int) {
        var snapshot = Data(count: maxPartyCount * sizePartySlot)

        for index in 0 ..< maxPartyCount {
            let offset = index * sizePartySlot
            snapshot.replaceSubrange(offset ..< (offset + sizePartySlot), with: getPartySlotBuffer(index: index))
        }

        return (snapshot, partyCount)
    }

    /// Restores a raw snapshot previously captured by ``capturePartyRaw()`` without running adaptation, conditioning, etc.
    func restorePartyRaw(from: Data, count: Int) {
        guard from.count >= (maxPartyCount * sizePartySlot) else {
            fatalError("Must restore from snapshot of entire party.")
        }

        for index in 0 ..< maxPartyCount {
            let offset = index * sizePartySlot
            let slice = from[offset ..< (offset + sizePartySlot)]

            setPartySlotRaw(from: slice, index: index)
        }

        partyCount = count
        state.isEdited = true
    }

    /// Swaps two occupied party slots verbatim without decrypting, healing, or otherwise modifying them.
    /// - returns `true` if the swap succeeded or was a no-op.
    func swapPartySlots(_ index1: Int, _ index2: Int) -> Bool {
        if !hasParty || index1 >= partyCount || index2 >= partyCount {
            return false
        }

        if index1 == index2 {
            return true
        }

        let slotBuffer1 = getPartySlotBuffer(index: index1)
        let slotBuffer2 = getPartySlotBuffer(index: index2)

        setPartySlotRaw(from: slotBuffer1, index: index2)
        setPartySlotRaw(from: slotBuffer2, index: index1)

        state.isEdited = true
        return true
    }

    /// Reorders an occupied party slot to the `destination` by shifting raw slot bytes verbatim.
    func movePartySlot(_ source: Int, destination: Int) -> Bool {
        if !hasParty || source >= partyCount || destination >= maxPartyCount {
            return false
        }

        let target = min(destination, partyCount - 1)
        if source == target {
            return true
        }

        let sourceBuffer = getPartySlotBuffer(index: source)
        let step = source < target ? 1 : -1

        for index in stride(from: source, to: target, by: step) {
            setPartySlotRaw(from: getPartySlotBuffer(index: index), index: index + step)
        }

        setPartySlotRaw(from: sourceBuffer, index: target)

        state.isEdited = true
        return true
    }

    func deletePartySlot(_ slot: Int) {
        let updatedCount = partyCount - 1
        partyCount = updatedCount

        if slot > updatedCount { // data already empty, or out of range
            return
        }

        for index in (slot + 1) ... updatedCount {
            setPartySlotRaw(from: getPartySlotBuffer(index: index), index: index - 1)
        }

        var blank = blankPKM
        _ = setPartySlot(pk: &blank, index: updatedCount)
    }

    func isPartySlotNotEggOrEmpty(index: Int) -> Bool {
        let slot = getPartySlot(index: index)
        return !slot.isEgg && slot.species != .None
    }

    func isPartyAllEggs(except: Int?) -> Bool {
        if !hasParty {
            return false
        }

        for index in 0 ..< maxPartyCount {
            if index != except {
                if isPartySlotNotEggOrEmpty(index: index) {
                    return false
                }
            }
        }

        return true
    }

    // MARK: Boxes

    var boxCount: Int {
        24
    }

    var slotPerBoxCount: Int {
        30
    }

    var boxesCountUnlocked: Int = -1
    var slotCount: Int {
        boxCount * slotPerBoxCount
    }

    var boxOffset: Int = 0
    var hasBoxes: Bool {
        boxOffset > -1
    }

    var boxFlags: [Int] = []

    var isStorageFull: Bool {
        getNextOpenBoxSlot() == nil
    }

    var boxPKM: [Pk] {
        get {
            var pkm: [Pk] = []

            for index in 0 ..< boxCount {
                pkm.append(contentsOf: getBoxPKM(index: index))
            }
            return pkm
        }
        set {
            guard newValue.count <= slotCount else {
                fatalError("Cannot set more than \(slotCount) PKM.")
            }

            for box in 0 ..< boxCount {
                for slot in 0 ..< slotPerBoxCount {
                    let boxSlot: BoxSlot = (box, slot)

                    var pk = newValue[getIndex(for: boxSlot)]

                    if !isBoxSlotOverwriteProtected(boxSlot) {
                        _ = setBoxSlot(pk: &pk, boxSlot: boxSlot)
                    }
                }
            }
        }
    }

    /// Local memory storage for all boxes.
    var boxBuffer: Data = .init(count: 0)

    /// Gets the `box` and `slot` indexes corresponding to a plain slot `index`.
    func getBoxSlotIndexes(for index: Int) -> BoxSlot {
        let box = Int(index / slotPerBoxCount)
        let slot = index % slotPerBoxCount

        guard box < boxCount else {
            fatalError("Index is outside of current box count.")
        }

        return (box, slot)
    }

    func getIndex(for boxSlot: BoxSlot) -> Int {
        (boxSlot.box * slotPerBoxCount) + boxSlot.slot
    }

    func getBoxOffset(box: Int) -> Int {
        fatalError("Must be implemented by subclass.")
    }

    func getBoxSlotOffset(_ boxSlot: BoxSlot) -> Int {
        getBoxOffset(box: boxSlot.box) + (boxSlot.slot * sizeBoxSlot)
    }

    func getBoxSlotOffset(index: Int) -> Int {
        getBoxSlotOffset(getBoxSlotIndexes(for: index))
    }

    /// Gets a copy of the exact `Data` for an entire box.
    func getBoxBuffer(index: Int) -> Data {
        let offset = getBoxOffset(box: index) + boxBuffer.startIndex
        return boxBuffer[offset ..< (offset + sizeBoxSlot)]
    }

    /// Gets a copy of the exact `Data` for a box slot, including any slot-adjacent footer bytes.
    func getBoxSlotBuffer(_ boxSlot: BoxSlot) -> Data {
        let offset = getBoxSlotOffset(boxSlot) + boxBuffer.startIndex
        return boxBuffer[offset ..< (offset + sizeBoxSlot)]
    }

    /// Gets a copy of the exact `Data` for a box slot, including any slot-adjacent footer bytes.
    func getBoxSlotBuffer(index: Int) -> Data {
        getBoxSlotBuffer(getBoxSlotIndexes(for: index))
    }

    func getNextOpenBoxSlot(lastKnownOccupied: Int = -1) -> Int? {
        for index in (lastKnownOccupied + 1) ..< slotCount {
            let offset = getBoxSlotOffset(index: index)

            if !isPKMPresent(in: boxBuffer[(boxBuffer.startIndex + offset)...]) {
                return index
            }
        }
        return nil
    }

    func getBoxPKM(index: Int) -> [Pk] {
        var pkm: [Pk] = []
        for slot in 0 ..< slotPerBoxCount {
            pkm.append(getBoxSlot((box: index, slot: slot)))
        }

        return pkm
    }

    func getBoxSlot(buffer: Data) -> Pk {
        var slice = buffer.prefix(sizeStored)
        return getDecryptedPKM(from: &slice)
    }

    func getBoxSlot(offset: Int) -> Pk {
        getBoxSlot(buffer: boxBuffer.suffix(from: offset))
    }

    func getBoxSlot(slotIndex: Int) -> Pk {
        getBoxSlot(offset: getBoxSlotOffset(index: slotIndex))
    }

    func getBoxSlot(_ boxSlot: BoxSlot) -> Pk {
        getBoxSlot(offset: getBoxSlotOffset(boxSlot))
    }

    /// Updates a box-slot to contain a ``PKMProtocol``, with conditioning according to `settings`.
    func setBoxSlot(pk: inout Pk, boxSlot: BoxSlot, settings: EntityImportSettings = .defaultSettings) -> EntityWriteChanges {
        // in unified storage saves (ex, LGPE), party members are in boxBuffer and flagged accordingly
        // so we'll check isParty instead of assuming false
        let isParty = getBoxSlotFlags(boxSlot).getParty() != nil

        var slotBufferCopy = getBoxSlotBuffer(boxSlot)

        let changes = writePKM(&pk, to: &slotBufferCopy, writeKind: .box, isParty: isParty, settings: settings)

        let offset = getBoxSlotOffset(boxSlot) + boxBuffer.startIndex
        boxBuffer.replaceSubrange(offset ..< (offset + slotBufferCopy.count), with: slotBufferCopy)

        return changes
    }

    /// Updates a box-slot at the given `index` to contain a ``PKMProtocol``, with conditioning according to `settings`.
    func setBoxSlot(pk: inout Pk, index: Int, settings: EntityImportSettings = .defaultSettings) -> EntityWriteChanges {
        return setBoxSlot(pk: &pk, boxSlot: getBoxSlotIndexes(for: index), settings: settings)
    }

    /// Copies the raw bytes for a box-slot into `Data` without decryption or conditioning.
    func copyBoxSlotRaw(_ boxSlot: BoxSlot, to data: inout Data) {
        let slotBufferCopy = getBoxSlotBuffer(boxSlot)
        data.replaceSubrange(data.startIndex ..< (data.startIndex + slotBufferCopy.count), with: slotBufferCopy)
    }

    /// Copies the raw bytes for a box-slot at the given `index` into `Data` without decryption or conditioning.
    func copyBoxSlotRaw(index: Int, to data: inout Data) {
        let slotBufferCopy = getBoxSlotBuffer(index: index)
        data.replaceSubrange(data.startIndex ..< (data.startIndex + slotBufferCopy.count), with: slotBufferCopy)
    }

    /// Writes raw bytes directly to the given box without entity adaptation, conditioning, etc.
    func setBoxRaw(from data: Data, index: Int) {
        let offset = getBoxOffset(box: index) + boxBuffer.startIndex
        boxBuffer.replaceSubrange(offset ..< (offset + data.count), with: data)
    }

    /// Writes raw bytes directly to the given box-slot without entity adaptation, conditioning, etc.
    func setBoxSlotRaw(from data: Data, boxSlot: BoxSlot) {
        let offset = getBoxSlotOffset(boxSlot) + boxBuffer.startIndex
        boxBuffer.replaceSubrange(offset ..< (offset + data.count), with: data)
    }

    /// Writes raw bytes directly to the box-slot at the given `index` without entity adaptation, conditioning, etc.
    func setBoxSlotRaw(from data: Data, index: Int) {
        setBoxSlotRaw(from: data, boxSlot: getBoxSlotIndexes(for: index))
    }

    /// Swaps two box-slots verbatim without decryption or conditioning. Updates any ``protectedSlots`` that reference either box-slot.
    /// - returns: `true` if the swap succeeded or was a no-op.
    func swapBoxSlots(_ boxSlot1: BoxSlot, _ boxSlot2: BoxSlot) -> Bool {
        if !hasBoxes {
            return false
        }

        if boxSlot1.box >= boxCount || boxSlot2.box >= boxCount {
            return false
        }

        if boxSlot1.slot >= slotPerBoxCount || boxSlot2.slot >= slotPerBoxCount {
            return false
        }

        if boxSlot1 == boxSlot2 {
            return true
        }

        if isBoxSlotLocked(boxSlot1) || isBoxSlotLocked(boxSlot2) || isBoxSlotSwapProtected(boxSlot1) || isBoxSlotSwapProtected(boxSlot2) {
            return false
        }

        let slot1Buffer = getBoxSlotBuffer(boxSlot1)
        let slot2Buffer = getBoxSlotBuffer(boxSlot2)

        setBoxSlotRaw(from: slot2Buffer, boxSlot: boxSlot1)
        setBoxSlotRaw(from: slot1Buffer, boxSlot: boxSlot2)

        protectedSlots = ProtectedSlotsUtil.getSwappedSlots(getIndex(for: boxSlot1), getIndex(for: boxSlot2), protected: protectedSlots)

        state.isEdited = true
        return true
    }

    /// Swaps the two-box-slots corresponding to the provided indexes verbatim without decryption or conditioning. Updates any ``protectedSlots`` that reference either slot.
    /// - returns `true `if the swap succeeded or was a no-op.
    func swapBoxSlots(_ index1: Int, _ index2: Int) -> Bool {
        if index1 >= slotCount || index2 >= slotCount {
            return false
        }

        return swapBoxSlots(getBoxSlotIndexes(for: index1), getBoxSlotIndexes(for: index2))
    }

    func swapBoxes(_ box1: Int, _ box2: Int) -> Bool {
        if box1 == box2 {
            return true
        }

        if box1 >= boxCount || box2 >= boxCount {
            return false
        }

        if !isBoxMovable(index: box1) || !isBoxMovable(index: box2) {
            return false
        }

        let box1Buffer = getBoxBuffer(index: box1)
        let box2Buffer = getBoxBuffer(index: box2)

        setBoxRaw(from: box2Buffer, index: box1)
        setBoxRaw(from: box1Buffer, index: box2)

        if let named = self as? BoxDetailName {
            named.swapBoxNames(box1, box2)
        }

        if let papered = self as? BoxDetailWallpaper {
            papered.swapBoxWallpapers(box1, box2)
        }

        protectedSlots = ProtectedSlotsUtil.getSwappedBoxes(box1, box2, slotsPerBox: slotPerBoxCount, protected: protectedSlots)
        return true
    }

    /// Sorts all ``PKMProtocol`` within the specified range of boxes according to the provided sorting function.
    /// - returns: Count of repositioned ``PKMProtocol`` slots.
    func sortBoxes(in range: Range<Int>, by: (Pk, Pk) -> Bool, isReverse: Bool = false) -> Int {
        let slotRange = (range.lowerBound * slotPerBoxCount) ..< (range.upperBound * slotPerBoxCount)

        let original = Array(boxPKM[slotRange])

        var repositioned = boxPKM[slotRange].enumerated().compactMap { index, element in
            !isBoxSlotOverwriteProtected(index: slotRange.lowerBound + index) ? element : nil
        }

        repositioned.sort(by: by)
        if isReverse {
            repositioned.reverse()
        }

        let repositionedCount = zip(repositioned, original).filter { $0.id != $1.id }.count

        protectedSlots = ProtectedSlotsUtil.getRepointedFromLists(original: original, modified: repositioned, start: 0, protected: protectedSlots)

        var originalBuffer = Data(count: boxPKM.count * sizeBoxSlot)
        var originalIndexes: [String: Int] = [:]
        for index in 0 ..< boxPKM.count {
            copyBoxSlotRaw(index: index, to: &originalBuffer)
            originalIndexes[boxPKM[index].id] = index
        }

        for index in 0 ..< repositioned.count {
            var pk = repositioned[index]

            let srcIndex = originalIndexes[pk.id]
            guard srcIndex != nil else {
                _ = setBoxSlot(pk: &pk, index: index, settings: .verbatim)
                continue
            }

            if srcIndex! != index {
                let offset = srcIndex! * sizeBoxSlot
                setBoxSlotRaw(from: originalBuffer[offset ..< (offset + sizeBoxSlot)], index: index)
            }
        }

        return repositionedCount
    }

    /// Removes all ``PKMProtocol`` within the specified range of boxes that meet the given criteria.
    /// - returns: Count of deleted ``PKMProtocol`` slots.
    func clearBoxes(in range: Range<Int>? = nil, where criteria: (Pk) -> Bool) -> Int {
        var blank = Data(count: sizeBoxSlot)
        writePKMForBox(&blankPKM, to: &blank)

        var countDeleted = 0

        for boxIndex in range ?? 0 ..< boxCount {
            for slotIndex in 0 ..< slotPerBoxCount {
                let boxSlot: BoxSlot = (box: boxIndex, slot: slotIndex)

                if isBoxSlotOverwriteProtected(boxSlot) {
                    continue
                }

                let offset = getBoxSlotOffset(boxSlot) + boxBuffer.startIndex
                if !isPKMPresent(in: boxBuffer[offset...]) {
                    continue
                }

                let pk = getBoxSlot(boxSlot)
                if !criteria(pk) {
                    continue
                }

                boxBuffer.replaceSubrange(offset ..< (offset + blank.count), with: blank)
                countDeleted += 1
            }
        }

        return countDeleted
    }

    /// Removes all ``PKMProtocol`` within the specified range of boxes according to the provided action.
    /// - returns: Count of modified ``PKMProtocol`` slots.
    func modifyBoxes(in range: Range<Int>? = nil, action: (inout Pk) -> Void) -> Int {
        var countModified = 0

        for boxIndex in range ?? 0 ..< boxCount {
            for slotIndex in 0 ..< slotPerBoxCount {
                let boxSlot: BoxSlot = (box: boxIndex, slot: slotIndex)

                if isBoxSlotOverwriteProtected(boxSlot) {
                    continue
                }

                let offset = getBoxSlotOffset(boxSlot) + boxBuffer.startIndex
                if !isPKMPresent(in: boxBuffer[offset...]) {
                    continue
                }

                var pk = getBoxSlot(boxSlot)
                action(&pk)

                _ = setBoxSlot(pk: &pk, boxSlot: boxSlot, settings: .none)
                countModified += 1
            }
        }

        return countModified
    }

    /// Compresses ``boxData`` by moving empty storage slots to the end, retaining all existing data.
    /// - parameters:
    ///     - repoint: An array of slot indexes that need to be updated if that slot moves.
    /// - returns: A tuple with whether ``boxData`` was updated; the count of actual ``PKMProtocol`` stored; and an updated array of slot indexes.
    /// - remark: In part, originally in `Saves/Util/StorageUtil`
    func compressBoxStorage(repoint: [Int]) -> (Bool, Int, [Int]) {
        var updatedPointers = Array(repoint)

        var didShift = false
        var counter = 0

        var emptyData = Data(count: 0)

        for index in 0 ..< slotCount {
            let offset = getBoxSlotOffset(index: index) + boxBuffer.startIndex

            if isPKMPresent(in: boxBuffer[offset...]) {
                // if counter and index are out of sync, we've passed at least one empty slot and need to fill it
                if counter != index {
                    didShift = true

                    let destination = getBoxSlotOffset(index: counter) + boxBuffer.startIndex
                    let source = boxBuffer[offset ..< (offset + sizeBoxSlot)]

                    boxBuffer.replaceSubrange(destination ..< (destination + sizeBoxSlot), with: source)

                    updatedPointers = ProtectedSlotsUtil.getRepointedFromIndexes(original: index, modified: counter, pointers: updatedPointers)
                }

                counter += 1

            } else {
                // Want to retain any existing data, so will keep this chunk of empty data to place at the end
                emptyData.append(boxBuffer[offset ..< (offset + sizeBoxSlot)])
            }
        }

        let emptyOffset = counter + boxBuffer.startIndex
        boxBuffer.replaceSubrange(emptyOffset ..< (emptyOffset + emptyData.count), with: emptyData)

        return (didShift, counter, updatedPointers)
    }

    /// - remark: Originally part of `Saves/Util/StorageUtil`
    func findSlotIndex(where criteria: (Pk) -> Bool, indexLessThan: Int) -> Int? {
        for index in 0 ..< indexLessThan {
            let pk = getBoxSlot(slotIndex: index)

            if criteria(pk) {
                return index
            }
        }

        return nil
    }

    // MARK: Box Flags and Protections

    let boxTeamSlots: [Int] = []
    var protectedSlots: [[Int]] = [[]]

    func getBoxSlotFlags(index: Int) -> StorageSlotSource {
        .none
    }

    func getBoxSlotFlags(_ boxSlot: BoxSlot) -> StorageSlotSource {
        getBoxSlotFlags(index: getIndex(for: boxSlot))
    }

    func isBoxSlotLocked(index: Int) -> Bool {
        getBoxSlotFlags(index: index).contains(.locked)
    }

    func isBoxSlotLocked(_ boxSlot: BoxSlot) -> Bool {
        getBoxSlotFlags(boxSlot).contains(.locked)
    }

    func isBoxSlotOverwriteProtected(index: Int) -> Bool {
        getBoxSlotFlags(index: index).isOverwriteProtected()
    }

    func isBoxSlotOverwriteProtected(_ boxSlot: BoxSlot) -> Bool {
        getBoxSlotFlags(boxSlot).isOverwriteProtected()
    }

    func isBoxSlotSwapProtected(_ boxSlot: BoxSlot) -> Bool {
        false
    }

    func isRegionOverwriteProtected(min: Int, max: Int) -> Bool {
        if protectedSlots.count == 0 {
            return false
        }

        for slots in protectedSlots {
            for index in slots {
                if isBoxSlotOverwriteProtected(index: index) {
                    if index >= min && index < max {
                        return true
                    }
                }
            }
        }

        return false
    }

    func isAnySlotLockedInBox(start: Int, end: Int) -> Bool {
        if protectedSlots.count == 0 {
            return false
        }

        let min = start * slotPerBoxCount
        let max = (end + 1) * slotPerBoxCount

        for slots in protectedSlots {
            for index in slots {
                if isBoxSlotLocked(index: index) {
                    if index >= min && index < max {
                        return true
                    }
                }
            }
        }

        return false
    }

    /// - remark: Originally `IsBoxAbleToMove`.
    func isBoxMovable(index: Int) -> Bool {
        let min = slotPerBoxCount * index
        let max = min + slotPerBoxCount

        return !isRegionOverwriteProtected(min: min, max: max)
    }

    // MARK: Box Binaries

    func getPCBinary() -> Data {
        var result = Data(count: sizeBoxSlot * slotCount)

        for index in 0 ..< slotCount {
            var pk = getBoxSlot(slotIndex: index)

            let sliceOffset = index * sizeBoxSlot
            let sliceRange = sliceOffset ..< (sliceOffset + sizeBoxSlot)
            var slice = result[sliceRange]

            writePKMForBox(&pk, to: &slice)

            result.replaceSubrange(sliceRange, with: slice)
        }

        return result
    }

    func getBoxBinary(index: Int) -> Data {
        var result = Data(count: sizeBoxSlot * slotPerBoxCount)

        for slotIndex in 0 ..< slotPerBoxCount {
            var pk = getBoxSlot((box: index, slot: slotIndex))

            let sliceOffset = index * sizeBoxSlot
            let sliceRange = sliceOffset ..< (sliceOffset + sizeBoxSlot)
            var slice = result[sliceRange]

            writePKMForBox(&pk, to: &slice)

            result.replaceSubrange(sliceRange, with: slice)
        }

        return result
    }

    func setPCBinary(to data: inout Data, settings: EntityImportSettings = .defaultSettings) -> Bool {
        if isRegionOverwriteProtected(min: 0, max: slotCount) {
            return false
        }

        return setConcatenatedBuffer(to: &data, expectedCount: slotCount, start: 0, settings: settings)
    }

    func setBoxBinary(to data: inout Data, box: Int, settings: EntityImportSettings = .defaultSettings) -> Bool {
        let start = box * slotPerBoxCount
        let end = start + slotPerBoxCount

        if isRegionOverwriteProtected(min: start, max: end) {
            return false
        }

        return setConcatenatedBuffer(to: &data, expectedCount: slotPerBoxCount, start: start, settings: settings)
    }

    func setConcatenatedBuffer(to data: inout Data, expectedCount: Int, start: Int = 0, settings: EntityImportSettings = .defaultSettings) -> Bool {
        let expectedLength = expectedCount * sizeBoxSlot

        guard data.count == expectedLength else {
            fatalError("Destination for buffer is not the expected size.")
        }

        var counter = 0
        for index in stride(from: 0, to: data.count, by: sizeBoxSlot) {
            if isBoxSlotOverwriteProtected(index: counter) {
                continue
            }

            let sliceOffset = data.startIndex + index
            var slice = data[sliceOffset ..< (sliceOffset + sizeBoxSlot)]

            if settings.resolve(defaults: .defaultFlags) == .none {
                // set box slot raw slice, increment counter
                setBoxSlotRaw(from: slice, index: counter)
                counter += 1
            } else {
                if slice.count > sizeParty {
                    slice = slice.prefix(sizeParty)
                }

                decryptPKM(buffer: &slice)

                var pk = getPKM(from: slice)
                _ = setBoxSlot(pk: &pk, index: counter, settings: settings)
                counter += 1
            }
        }

        return true
    }

    // MARK: PokeDex

    var hasPokedex: Bool = false

    var seenCount: Int {
        Species.allCases.count { $0 <= limits.maxSpecies && getIsSeen($0) }
    }

    var caughtCount: Int {
        Species.allCases.count { $0 <= limits.maxSpecies && getIsCaught($0) }
    }

    var percentSeen: Int {
        Int(seenCount / limits.maxSpecies.rawValue)
    }

    var percentCaught: Int {
        Int(caughtCount / limits.maxSpecies.rawValue)
    }

    func getIsSeen(_ species: Species) -> Bool {
        false
    }

    func setIsSeen(_ species: Species, _ value: Bool) {}

    func getIsCaught(_ species: Species) -> Bool {
        false
    }

    func setIsCaught(_ species: Species, _ value: Bool) {}

    /// - remark: Originally `SetDex`.
    func updateDex(for: Pk) {}

    // MARK: Records

    /// - remark: Originally `SetRecord`.
    func updateRecord(for: Pk) {}

    // MARK: Writing

    func cloneInternal() -> Self {
        fatalError("Must be implemented by subclass.")
    }

    func clone() -> Self {
        let save = cloneInternal()
        save.metadata = metadata.cloneInternal(saveFile: save)

        return save
    }

    func setChecksums() {
        fatalError("Must be implemented by subclass.")
    }

    /// Re-constructs the file data with all local changes applied.
    func getFinalData() -> Data {
        setChecksums()
        return buffer
    }

    final func write(setting: BinaryExportSetting = .none) -> Data {
        let data = getFinalData()
        return metadata.finalize(data: data, setting: setting)
    }

    // MARK: MetaData

    var shortSummary: String {
        fatalError("Must be implemented by subclass.")
    }

    var fileExtension: String {
        fatalError("Must be implemented by subclass.")
    }

    var areChecksumsValid: Bool {
        fatalError("Must be implemented by subclass.")
    }

    var checksumInfo: String {
        fatalError("Must be implemented by subclass.")
    }

    var miscSaveInfo: String {
        ""
    }

    var isVersionValid: Bool {
        true
    }

    // MARK: Savedata Container Handling

    func setData(input: Data, offset: Int) {
        buffer.replaceSubrange(offset ..< (offset + input.count), with: input)
        state.isEdited = true
    }

    func copyChangesFrom(_ save: SaveFile<Pk>) {
        setData(input: save.buffer, offset: 0)
    }

    // MARK: Flags

    func getFlag(offset: Int, bitIndex: Int) -> Bool {
        FlagUtil.getFlag(data: buffer, offset: offset, bitIndex: bitIndex)
    }

    func setFlag(offset: Int, bitIndex: Int, value: Bool) {
        FlagUtil.setFlag(data: &buffer, offset: offset, bitIndex: bitIndex, value: value)
        state.isEdited = true
    }

    // MARK: From StringConvertable

    /// Reads a string from a byte array.
    func getString(data: Data) -> String {
        fatalError("Must be implemented by subclass.")
    }

    /// Loads a string character by character into the `text` array until a terminator is found or the end of the buffer is reached.
    func loadString(data: Data, text: inout [Character]) -> Int {
        fatalError("Must be implemented by subclass.")
    }

    /// Converts a string to a byte array.
    func setString(data: Data, text: [Character], length: Int, option: StringConverterOption) {
        fatalError("Must be implemented by subclass.")
    }
}
