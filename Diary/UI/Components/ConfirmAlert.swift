//
//  ConfirmAlert.swift
//  Diary
//
//  Created by Ricardo Müller on 08.02.26.
//

import Foundation

/// Represents a reusable confirmation dialog configuration.

struct ConfirmAlert: Identifiable {

    /// Unique identifier required for SwiftUI's `.alert(item:)`.
    let id = UUID()
    
    /// Title displayed at the top of the alert.
    let title: String
    
    /// Optional message displayed below the title.
    let message: String?

    /// Text for the confirmation button.
    let confirmTitle: String
    
    /// Text for the cancel button.
    let cancelTitle: String
    
    /// Action executed when the user confirms.
    let onConfirm: (() -> Void)?
}
