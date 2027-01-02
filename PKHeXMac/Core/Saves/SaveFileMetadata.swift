//
//  SaveFileMetadata.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 11/23/26.
//

import Foundation
import System

enum SaveExtensions {
    static let custom: [String] = [
        "sav", // standard,
        "dat", // Virtual Console data
        "gci", // Dolphin GameCubeImage
        "dsv", // DeSuMe
        "srm", // RetroArch
        "fla", // flash
        "SaveRAM" // BizHawk
    ]
}

/// Tracks information about where a `SaveFile` originated from, and provides logic for saving to a file.
struct SaveFileMetadata<Pk: PKMProtocol> {
    let save: SaveFile<Pk>?
    
    /// Full path where `save` originated from.
    var filePath: FilePath?
    
    /// File name of `save`.
    /// - remark: This is not always the original file name; we try to strip out Backup name markings to get the original file name.
    var fileName: String?
    
    /// Directory in which `save` was saved in.
    var fileFolder: FilePath?
    
    private var header: Data = .init()
    private var footer: Data = .init()
    
    var hasHeader: Bool { !header.isEmpty }
    var hasFooter: Bool { !footer.isEmpty }
    
    private var handler: SaveHandler?
    
    /// Indicates whether the save file is a backup matching this program's naming convention.
    var isBackup: Bool {
        filePath?.extension == "bak"
    }
    
    /// Simple summary of save file, to help differentiate from other save files with the same filename.
    private var bakSuffix: String {
        ".bak" // TODO: interpolate save.shortSummary
    }
    
    /// File dialog filter to help save the file.
    var filter: String {
        let noFilter = "All Files|*.*"
        
        let other = getSuggestedExtension()
        
        if other.count == 0 {
            return noFilter
        }
        
        return "|*\(other)|\(noFilter)" // TODO: interpolate save.getType().name, other
    }

    init(save: SaveFile<Pk>?) {
        self.save = save
    }
    
    /// Creates final save file data from the input `data` with `header` and `footer` appended  if requested.
    func finalize(data: Data, setting: BinaryExportSetting) -> Data {
        if hasFooter && setting != BinaryExportSetting.excludeFooter {
            return data + footer
        } else if hasHeader && setting != BinaryExportSetting.excludeHeader {
            return header + data
        } else if setting != BinaryExportSetting.excludeFinalize {
            handler?.finalize(input: data)
        }
        
        return data
    }
    
    /// Sets details of any trimmed `header` and `footer` to a `SaveFile` object.
    mutating func setExtraInfo(header: Data, footer: Data, handler: SaveHandler) {
        self.header = header
        self.footer = footer
        self.handler = handler
    }
    
    /// Sets details using attributes from another `SaveFileMetadata`.
    mutating func setExtraInfo(otherMetadata: SaveFileMetadata) {
        header = otherMetadata.header
        footer = otherMetadata.footer
        handler = otherMetadata.handler
        
        guard let otherPath = otherMetadata.filePath else {
            setAsBlank()
            return
        }
        
        setAsLoadedFile(path: otherPath)
    }
    
    /// Sets details using attributes from a file path.
    mutating func setExtraInfo(path: FilePath) {
        setAsLoadedFile(path: path)
    }
    
    mutating func setAsBlank() {
        fileFolder = nil
        filePath = nil
        fileName = "Blank Save File"
    }
    
    mutating func setAsLoadedFile(path: FilePath) {
        filePath = path
        fileFolder = path.removingLastComponent()
        fileName = getFileName(path: path)
    }
    
    func getFileName(path: FilePath) -> String {
        var name = path.lastComponent?.string ?? ""
        let bakName = PathUtil.cleanFileName(bakSuffix)
        
        if name.hasSuffix(bakName) {
            name = name.replacingOccurrences(of: bakName, with: "")
        }
        
        if name.contains(".bin") {
            if name.hasPrefix("savedata ") {
                return "savedata.bin"
            } else if name.hasPrefix("bankdata ") {
                return "bankdata.bin"
            }
        }
        
        if name.hasPrefix("main") {
            return "main"
        }
        
        return trimName(name: name)
    }
    
    // TODO: revisit once actually dealing with saving files
    func trimName(name: String) -> String {
        return name
    }
    
    /// Gets the suggested file extension when writing to a saved file.
    func getSuggestedExtension() -> String {
        guard filePath != nil else {
            return filePath?.extension ?? ""
        }
        
        if hasFooter && [4, 5].contains(save?.generation ?? 0) {
            return ".dsv"
        }
        
        return save?.fileExtension ?? ""
    }
    
    /// Gets suggested export options for the save file.
    func getSuggestedFlags(fileExtension: String) -> BinaryExportSetting {
        var flags: BinaryExportSetting = .none
        
        guard let name = fileName else {
            return flags
        }
        
        if name.hasSuffix(".dsv") && fileExtension != ".dsv" {
            flags = BinaryExportSetting(rawValue: flags.rawValue | BinaryExportSetting.excludeFooter.rawValue) ?? .none
        } else if name.hasSuffix(".gci") && fileExtension != ".gci" {
            flags = BinaryExportSetting(rawValue: flags.rawValue | BinaryExportSetting.excludeHeader.rawValue) ?? .none
        }
        
        return flags
    }
    
    func cloneInternal(saveFile: SaveFile<Pk>) -> SaveFileMetadata {
        var clone = SaveFileMetadata(save: saveFile)
        clone.filePath = filePath
        clone.fileName = fileName
        clone.fileFolder = fileFolder
        clone.handler = handler
        
        clone.header = Data(header)
        clone.footer = Data(footer)
        
        return clone
    }
}
