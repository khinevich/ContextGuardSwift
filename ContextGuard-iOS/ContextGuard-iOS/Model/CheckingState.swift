//
//  CheckingState.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import Foundation

enum CheckingState: Equatable {
    case idle
    case analyzing
    case completed
    case failed(CheckFailure)
}

/// Why a check could not be completed, in words for the user.
struct CheckFailure: Error, Equatable {
    /// What happened: "Too Much Text".
    let title: String
    /// Details, and what the user can do.
    let message: String
}

/// How far a running check is. The model looks for candidates first and then judges each one.
enum CheckProgress: Equatable {
    case comparing
    /// `current` starts at 1.
    case confirming(current: Int, total: Int)
}
