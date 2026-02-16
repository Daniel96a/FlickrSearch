//
//  SearchViewModelTests.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-15.
//

@testable import FlickrSearch // <-- Replace with your app/module name
import Foundation
import Testing

private typealias ViewModel = SearchView.ViewModel

@Suite("SearchView+ViewModel")
@MainActor
struct SearchViewModelTests {
    @Test("Initial state is correct")
    func initialState() {
        let fakeRepo = SearchPhotosUseCaseFake()
        let vm = ViewModel(searchUseCase: fakeRepo)

        #expect(vm.photos.isEmpty)
        #expect(vm.isFetching == false)
        #expect(vm.isSearching == false)
        #expect(vm.query == "")
        #expect(vm.sortedBy == .relevance)
        #expect(vm.errorMessage == nil)
        #expect(vm.searchFieldFocus == false)
        #expect(vm.searchedTerm == nil)
    }

    @Test("Whitespace query short-circuits and clears state")
    func whitespaceQueryShortCircuits() async {
        let fakeRepo = SearchPhotosUseCaseFake()
        let vm = ViewModel(searchUseCase: fakeRepo)

        vm.query = "   \n\t  "
        await vm.search()

        #expect(vm.photos.isEmpty)
        #expect(vm.isSearching == false)
        #expect(vm.isFetching == false)
        #expect(vm.errorMessage == nil)
        #expect(vm.searchedTerm == nil)

        // No calls should be made to the use case.
        let calls = await fakeRepo.calls
        #expect(calls.isEmpty)
    }

    @Test("Successful search forwards params and sets photos; non-empty clears noSearchResultsForTerm")
    func successfulSearch() async {
        let fakeRepo = SearchPhotosUseCaseFake()
        await fakeRepo.set(queuedResults: [.success(makePhotos(["a1", "a2"]))])

        let vm = ViewModel(searchUseCase: fakeRepo)
        vm.sortedBy = .relevance
        vm.query = "  sunset  "

        await vm.search()

        // The ViewModel has a 0.3s debounce before starting the inner Task.
        // Wait for isSearching to become false to assert final state.
        let finished = await delayedExpectation(timeout: .seconds(2)) {
            !vm.isFetching
        }
        #expect(finished, "search did not finish within timeout")

        // Assert final state
        #expect(vm.errorMessage == nil)
        #expect(vm.isFetching == false)
        #expect(vm.isSearching == false)
        #expect(vm.photos.count == 2)
        #expect(vm.searchedTerm == "sunset")

        // Assert forwarding with trimmed query
        let calls = await fakeRepo.calls
        #expect(calls.count == 1)
        #expect(calls[0].query == "sunset")
        #expect(calls[0].page == 1)
        #expect(calls[0].perPage == 50)
        #expect(calls[0].sortOption == .relevance)
    }

    @Test("Empty results set noSearchResultsForTerm to the trimmed query")
    func emptyResultsSetNoResultsTerm() async {
        let fakeRepo = SearchPhotosUseCaseFake()
        await fakeRepo.set(queuedResults: [.success([])])

        let vm = ViewModel(searchUseCase: fakeRepo)
        vm.query = "   kittens  "

        await vm.search()

        let finished = await delayedExpectation { !vm.isFetching }
        #expect(finished)

        #expect(vm.photos.isEmpty)
        #expect(vm.searchedTerm == "kittens")
        #expect(vm.errorMessage == nil)
        #expect(vm.isFetching == false)
    }

    @Test("Errors set errorMessage and clear photos")
    func errorsSurfaceToErrorMessage() async {
        enum StubError: Error, Sendable { case backend }

        let fakeRepo = SearchPhotosUseCaseFake()
        await fakeRepo.set(queuedResults: [.failure(StubError.backend)])

        let vm = ViewModel(searchUseCase: fakeRepo)
        vm.query = "fail me"

        await vm.search()

        let finished = await delayedExpectation { !vm.isSearching }
        #expect(finished)

        #expect(vm.photos.isEmpty)
        #expect(vm.searchedTerm == nil)
        #expect(vm.isFetching == false)
        #expect(vm.errorMessage != nil)
    }

    @Test("Second search cancels the first; latest result wins")
    func cancellationLatestWins() async {
        // Configure the fake so the first call is slow and the second is fast.
        let fakeRepo = SearchPhotosUseCaseFake()

        await fakeRepo.set(
            queuedResults: [
                .success(makePhotos(["first"])), // First call result (should be canceled)
                .success(makePhotos(["second"])) // Second call result (should win)
            ],
            artificialDelay: .seconds(0.5)
        )

        let vm = ViewModel(searchUseCase: fakeRepo)

        // Start the first search.
        vm.query = "first"
        Task {
            await vm.search()
        }

        // Wait longer than the view model's debounce so the first inner task starts,
        // but less than the fake's delay so it will still be running when we cancel it.
        try? await Task.sleep(for: .seconds(0.35))

        // Start the second search which cancels the first inner task.
        vm.query = "second"
        Task {
            await vm.search()
        }

        // Wait until the second completes.
        let finished = await delayedExpectation(timeout: .seconds(2)) {
            !vm.isFetching
        }
        try? await Task.sleep(for: .seconds(2))
        #expect(finished)

        // The final photos should be from the second run.
        #expect(vm.photos.count == 1)
        #expect(vm.photos.first?.id == "second")
        #expect(vm.searchedTerm == "second")
        #expect(vm.errorMessage == nil)

        // Verify both calls were made (first was canceled, but still invoked)
        let calls = await fakeRepo.calls
        #expect(calls.count == 2)
        #expect(calls[0].query == "first")
        #expect(calls[1].query == "second")
    }
}

// MARK: - Mocks

private actor SearchPhotosUseCaseFake: SearchPhotosUseCase {
    struct Call: Equatable, Sendable {
        let query: String
        let page: Int
        let perPage: Int
        let sortOption: SearchPhotosSortOption
    }

    var queuedResults: [Result<[Photo], Error>] = []
    var defaultResult: Result<[Photo], Error> = .success([])
    var artificialDelay: Duration = .zero

    private(set) var calls: [Call] = []

    func set(
        queuedResults: [Result<[Photo], Error>],
        defaultResult: Result<[Photo], Error> = .success([]),
        artificialDelay: Duration = .zero
    ) {
        self.queuedResults = queuedResults
        self.defaultResult = defaultResult
        self.artificialDelay = artificialDelay
    }

    func execute(
        query: String,
        page: Int,
        perPage: Int,
        sortOption: SearchPhotosSortOption
    ) async throws -> [Photo] {
        calls
            .append(
                .init(
                    query: query,
                    page: page,
                    perPage: perPage,
                    sortOption: sortOption
                )
            )

        if artificialDelay > .zero {
            try? await Task.sleep(for: artificialDelay)
        }

        if !queuedResults.isEmpty {
            switch queuedResults.removeFirst() {
            case .success(let photos): return photos
            case .failure(let error): throw error
            }
        }

        switch defaultResult {
        case .success(let photos): return photos
        case .failure(let error): throw error
        }
    }
}

// MARK: Test helpers

/// You likely have a real `Photo` initializer. Replace this helper with yours if needed.
@MainActor
private func makePhotos(_ ids: [String]) -> [Photo] {
    // Example placeholders — adjust to match your domain model if required.
    // If your Photo requires more fields, fill them in here.
    return ids.map { id in
        Photo(
            id: id,
            title: "Photo \(id)",
            description: nil,
            ownerName: nil,
            dateTaken: nil,
            thumbnailURL: nil,
            imageURL: nil,
            tags: []
        )
    }
}
