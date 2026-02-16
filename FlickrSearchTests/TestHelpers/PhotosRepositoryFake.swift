//
//  PhotosRepositoryFake.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

@testable import FlickrSearch
import Foundation

final actor PhotosRepositoryFake: PhotosRepository {
    struct CapturedCall: Equatable, Sendable {
        let text: String
        let page: Int
        let perPage: Int
        let sortOption: SearchPhotosSortOption
    }

    var result: Result<[Photo], Error> = .success([])
    var latency: TimeInterval = 0

    private(set) var calls: [CapturedCall] = []

    func set(_ result: Result<[Photo], Error>, latency: TimeInterval = 0) {
        self.result = result
        self.latency = latency
    }

    func search(
        text: String,
        page: Int,
        perPage: Int,
        sortOption: SearchPhotosSortOption
    ) async throws -> [Photo] {
        calls.append(
            .init(
                text: text,
                page: page,
                perPage: perPage,
                sortOption: sortOption
            )
        )
        if latency > 0 {
            try? await Task.sleep(for: .seconds(latency))
        }
        switch result {
        case .success(let photos):
            return photos
        case .failure(let error):
            throw error
        }
    }
}
