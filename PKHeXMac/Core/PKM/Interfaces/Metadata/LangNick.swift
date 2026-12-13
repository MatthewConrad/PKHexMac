//
//  LangNick.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 3/4/24.
//

import Foundation

/// Exposes information about a nickname.
/// - remark: Formerly `ILangNick`
protocol Nicknamable {
    var nickname: String { get }
    var isNicknamed: Bool { get }
    var language: Int { get }
}
