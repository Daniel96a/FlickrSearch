//
//  Photo.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

public struct Photo: Hashable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let description: String?
    public let ownerName: String?
    public let dateTaken: Date?
    public let thumbnailURL: URL?
    public let imageURL: URL?
    public let tags: [String]

    public init(
        id: String,
        title: String,
        description: String?,
        ownerName: String?,
        dateTaken: Date?,
        thumbnailURL: URL?,
        imageURL: URL?,
        tags: [String]
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.ownerName = ownerName
        self.dateTaken = dateTaken
        self.thumbnailURL = thumbnailURL
        self.imageURL = imageURL
        self.tags = tags
    }
}
