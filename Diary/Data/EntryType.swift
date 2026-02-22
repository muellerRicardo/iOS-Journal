//
//  EntryType.swift
//  Diary
//
//  Created by Ricardo Müller on 06.02.26.
//

import SwiftData
import Foundation

/// Defines the category of a diary entry.

enum EntryType: String, Codable, CaseIterable, Identifiable {
    case thought
    case achievement
    
    var id: String { rawValue }
}
