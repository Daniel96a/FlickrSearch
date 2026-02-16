//
//  PhotosRepository.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

protocol PhotosRepository: Sendable {
    func search(text: String, page: Int, perPage: Int, sortOption: SearchPhotosSortOption) async throws -> [Photo]
}

extension PhotosRepository {
    func search(text: String, perPage: Int, sortOption: SearchPhotosSortOption = .relevance) async throws -> [Photo] {
        try await search(text: text, page: 1, perPage: perPage, sortOption: sortOption)
    }
}
