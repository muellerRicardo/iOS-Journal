//
//  ContentViewRoot.swift
//  Diary
//
//  Created by Ricardo Müller on 08.02.26.
//

import SwiftUI
import SwiftData

/// Root wrapper responsible for injecting dependencies into the app’s ViewModel.
/// SwiftUI provides the `ModelContext` through the environment,
/// but the `ContentViewModel` requires it during initialization.
/// This wrapper bridges that gap and ensures proper dependency injection.
/// This separation avoids accessing environment values inside an initializer, which is not supported directly in SwiftUI.
struct ContentViewRoot: View {

    /// Context for SwiftData persistence.
    @Environment(\.modelContext) private var context

    var body: some View {
        ContentViewRootWithContext(context: context)
    }
}

/// Internal container that creates and owns the `ContentViewModel`.
/// Uses `@StateObject` to ensure the ViewModel is created only once and survives SwiftUI view re-render cycles.
struct ContentViewRootWithContext: View {
    
    @StateObject private var vm: ContentViewModel
    
    init(context: ModelContext) {
        let handler = DiaryDataHandler(context: context)
        
        // Underscore access is required to manually initialize a `@StateObject`.
        _vm = StateObject(wrappedValue: ContentViewModel(handler: handler))
    }
    
    var body: some View {
        ContentView(vm: vm)
    }
}

#Preview {
    ContentViewRoot()
        .modelContainer(for: [DiaryData.self], inMemory: true)
}
