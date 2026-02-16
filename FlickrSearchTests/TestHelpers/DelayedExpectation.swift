//
//  DelayedExpectation.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-15.
//

/// Waits until a MainActor condition becomes true or times out.
@MainActor
@discardableResult
func delayedExpectation(
    timeout: Duration = .seconds(2),
    pollInterval: Duration = .milliseconds(10),
    _ condition: @escaping @MainActor () -> Bool
) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now + timeout
    while !condition() && clock.now < deadline {
        try? await Task.sleep(for: pollInterval)
        await Task.yield()
    }
    return condition()
}
