//
//  [Photo]+sample.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

@testable import FlickrSearch
import Foundation

extension [Photo] {
    @MainActor
    static func sample(count: Int, prefix: String = "p") -> [Photo] {
        (0 ..< count).map { i in
            Photo(
                id: "\(prefix)-\(i)",
                title: "Photo \(i)",
                description: nil,
                ownerName: nil,
                dateTaken: nil,
                thumbnailURL: URL(string: "https://example.com/\(prefix)-\(i).jpg"),
                imageURL: nil,
                tags: []
            )
        }
    }
}
