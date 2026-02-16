//
//  Endpoint.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

struct Endpoint: Sendable {
    let path: String
    var queryItems: [URLQueryItem] = []

    func urlRequest(baseURL: URL) throws -> URLRequest {
        var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = queryItems

        guard let url = components?.url else { throw URLError(.badURL) }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 30
        return req
    }
}
