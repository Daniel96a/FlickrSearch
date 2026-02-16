//
//  EndpointTests.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

@testable import FlickrSearch
import XCTest

@MainActor
final class EndpointTests: XCTestCase {
    func testSearchEndpointBuildsCorrectURL() throws {
        let endpoint = FlickrAPI.searchPhotos(
            apiKey: "abc",
            text: "cats",
            page: 2,
            perPage: 40,
            sortOption: .relevance
        )
        let request = try endpoint.urlRequest(baseURL: FlickrAPI.baseURL)
        let url = try XCTUnwrap(request.url)
        let comps = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

        XCTAssertEqual(comps.path, "/services/rest")
        let q = Dictionary(uniqueKeysWithValues: comps.queryItems!.map { ($0.name, $0.value ?? "") })
        XCTAssertEqual(q["method"], "flickr.photos.search")
        XCTAssertEqual(q["api_key"], "abc")
        XCTAssertEqual(q["text"], "cats")
        XCTAssertEqual(q["page"], "2")
        XCTAssertEqual(q["per_page"], "40")
        XCTAssertEqual(q["format"], "json")
        XCTAssertEqual(q["nojsoncallback"], "1")
        XCTAssertEqual(q["extras"], "url_q,url_m,date_taken,owner_name,description,tags")
        XCTAssertEqual(q["sort"], "relevance")
    }
}
