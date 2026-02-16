//
//  DefaultSearchPhotosUseCase.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

struct DefaultSearchPhotosUseCase: SearchPhotosUseCase {
    let repository: PhotosRepository

    func execute(query: String, page: Int, perPage: Int, sortOption: SearchPhotosSortOption = .relevance) async throws -> [Photo] {
        try await repository.search(
            text: query,
            page: page,
            perPage: perPage,
            sortOption: sortOption
        )
    }
}
