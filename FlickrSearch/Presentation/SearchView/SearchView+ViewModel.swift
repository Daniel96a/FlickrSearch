//
//  SearchViewModel.swift
//  flickr-search
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation
import SwiftUI

extension SearchView {
    @MainActor
    @Observable final class ViewModel {
        private(set) var photos: [Photo] = []

        private(set) var isFetching = false
        private(set) var isSearching = false
        var query: String = ""
        var sortedBy: SearchPhotosSortOption = .relevance
        var errorMessage: String?
        var searchFieldFocus = false

        private let searchUseCase: SearchPhotosUseCase
        @ObservationIgnored private var searchTask: Task<Void, Never>?

        var searchedTerm: String?

        init(searchUseCase: SearchPhotosUseCase) {
            self.searchUseCase = searchUseCase
        }

        private var trimmedSearch: String {
            query.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        func search() async {
            searchTask?.cancel()
            isSearching = true

            guard !trimmedSearch.isEmpty else {
                photos = []
                isSearching = false
                errorMessage = nil
                isFetching = false
                searchedTerm = nil
                return
            }

            errorMessage = nil

            try? await Task.sleep(for: .seconds(0.3))
            guard !Task.isCancelled else { return }

            isSearching = false
            isFetching = true

            do {
                let result = try await searchUseCase.execute(
                    query: trimmedSearch,
                    page: 1,
                    perPage: 50,
                    sortOption: sortedBy
                )
                searchedTerm = trimmedSearch
                photos = result

            } catch {
                guard !Task.isCancelled else { return }

                errorMessage = (error as NSError).localizedDescription
                photos = []
            }
            isFetching = false
        }
    }
}

extension SearchView.ViewModel {
    enum SearchState {
        case success(photos: [Photo], isSearching: Bool)
        case error
    }

    static var defaultViewModel: SearchView.ViewModel {
        .init(searchUseCase: UseCaseConfig.defaultSearchUseCase)
    }
}
