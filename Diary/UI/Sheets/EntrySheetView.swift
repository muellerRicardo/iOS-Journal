//
//  SheetEntry.swift
//  Diary
//
//  Created by Ricardo Müller on 08.02.26.
//

import SwiftUI

/// Allows the user to input:
/// - Optional location (free-form text)
/// - Required text content
///
/// Communicates the result back via the `onSave` callback.
struct EntrySheetView: View {
    
    /// Dismiss action for closing the sheet.
    @Environment(\.dismiss) private var dismiss
    
    /// Current input for the location (free form text).
    @State private var location: String = ""
    
    /// Current input for the actual text of the entry.
    @State private var text: String = ""

    /// Type of the current entry.
    let type: EntryType
    
    /// Callback executed when the user confirms saving.
    /// Provides cleaned text and optional location.
    let onSave: (String, String?) -> Void
    
    var body: some View {
            VStack {
                // --- Buttons ---
                HStack {
                    Spacer()
                    
                    Button {
                        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleanedText.isEmpty else { return }

                        let cleanedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)
                        let loc: String? = cleanedLocation.isEmpty ? nil : cleanedLocation

                        onSave(cleanedText, loc)
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .padding(10)
                            .imageScale(.large)
                            .foregroundStyle(.primary)
                            .tint(.white)
                            .background(Circle().fill(.green))
                    }
                }
                .padding()
                // --- Input Location ---
                TextField("Ort (optional)", text: $location)
                            .textFieldStyle(.roundedBorder)
                            .padding(12)
                
                Spacer()
                
                // --- Input Content ---
                TextEditor(text: $text).padding(12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
            }
        }
}
