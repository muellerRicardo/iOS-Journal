//
//  DiaryApp.swift
//  Diary
//
//  Created by Ricardo Müller on 06.02.26.
//

import SwiftUI
import SwiftData

@main
struct DiaryApp: App {
    var body: some Scene {
        WindowGroup {
            ContentViewRoot()
        }
        .modelContainer(for: [DiaryData.self])
    }
}
