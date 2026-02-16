//
//  DebouncedOnChangeModifier.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import SwiftUI

extension View {
    func onChange(
        of value: String,
        debounceFor debounceDuration: ContinuousClock.Duration,
        perform action: @escaping (String) -> Void
    ) -> some View {
        modifier(
            DebouncedOnChangeModifier(
                value: value,
                duration: debounceDuration,
                action: action
            )
        )
    }
}

private struct DebouncedOnChangeModifier: ViewModifier {
    let value: String
    let duration: ContinuousClock.Duration
    let action: (String) -> Void

    @State private var task: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .task(id: value) {
                task?.cancel()
                task = Task {
                    try? await Task
                        .sleep(for: duration)
                    guard !Task.isCancelled else { return }
                    await MainActor.run { action(value) }
                }
            }
            .onDisappear { task?.cancel() }
    }
}
