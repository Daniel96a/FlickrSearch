//
//  FlickrAPI.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

enum FlickrAPI {
    static let baseURL = URL(string: "https://api.flickr.com")!
    static let restPath = "/services/rest"

    static func searchPhotos(
        apiKey: String,
        text: String,
        page: Int,
        perPage: Int,
        sortOption: SearchPhotosSortOption
    ) -> Endpoint {
        var items: [URLQueryItem] = [
            .init(name: "method", value: "flickr.photos.search"),
            .init(name: "api_key", value: apiKey),
            .init(name: "text", value: text),
            .init(name: "page", value: String(page)),
            .init(name: "per_page", value: String(perPage)),
            .init(name: "format", value: "json"),
            .init(name: "nojsoncallback", value: "1"),
            .init(name: "extras", value: "url_q,url_m,date_taken,owner_name,description,tags")
        ]
        items.append(.init(name: sortOption.apiParamName, value: sortOption.apiParamValue))
        return Endpoint(path: restPath, queryItems: items)
    }
}
