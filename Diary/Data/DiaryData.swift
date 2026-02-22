//
//  DiaryData.swift
//  Diary
//
//  Created by Ricardo Müller on 06.02.26.
//

import Foundation
import SwiftData

/// Persistent model representing a single diary entry.
///
/// This model is stored using SwiftData.
/// Each entry belongs to exactly one day (determined by `ts`)
@Model
final class DiaryData {
    /// Unique identifier for the entry.
    var id: UUID
    
    /// Full timestamp of the entry; used for sorting and day grouping.
    var timestamp: Date
    
    /// The actual content of the entry.
    var text: String
    
    /// Optional user-defined location label for the entry.
    /// This is intentionally stored as free-form text (not coordinates) to allow creative and personal
    /// descriptions.
    var location: String?
    
    /// Raw representation of EntryType for persistence. Stored as String to avoid SwiftData enum issues.
    var typeRaw: String
    
    /// Computed enum representation of `typeRaw`. Not persisted directly.
    var type: EntryType {
        get { EntryType(rawValue: typeRaw) ?? .thought }
        set { typeRaw = newValue.rawValue }
    }
    
    init(text: String, location: String?, type: EntryType, timestamp: Date = Date()) {
        self.id = UUID()
        self.timestamp = timestamp
        self.text = text
        self.location = location
        self.typeRaw = type.rawValue
    }
}
