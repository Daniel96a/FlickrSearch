//
//  FlickrPhotosRepository.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

struct FlickrPhotosRepository: PhotosRepository {
    private let client: NetworkClient
    private let apiKey: String

    init(client: NetworkClient, apiKey: String) {
        self.client = client
        self.apiKey = apiKey
    }

    func search(text: String, page: Int, perPage: Int, sortOption: SearchPhotosSortOption = .relevance) async throws -> [Photo] {
        let endpoint = FlickrAPI.searchPhotos(
            apiKey: apiKey,
            text: text,
            page: page,
            perPage: perPage,
            sortOption: sortOption
        )
        let request = try endpoint.urlRequest(baseURL: FlickrAPI.baseURL)
        let (data, _) = try await client.data(for: request)
        let dto = try JSONDecoder().decode(SearchPhotosResponseDTO.self, from: data)
        return dto.photos.photo.map { $0.toDomain() }
    }
}
