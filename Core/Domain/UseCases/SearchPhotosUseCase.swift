//
//  SearchPhotosUseCase.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

protocol SearchPhotosUseCase: Sendable {
    func execute(
        query: String,
        page: Int,
        perPage: Int,
        sortOption: SearchPhotosSortOption
    ) async throws -> [Photo]
}

extension SearchPhotosUseCase {
    static var defaultUseCase: SearchPhotosUseCase {
        UseCaseConfig.defaultSearchUseCase
    }
}
