//
//  SearchPhotosResponseDTOTests.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

@testable import FlickrSearch
import Foundation
import Testing

@Suite("Flickr DTO Decoding & Behavior")
@MainActor
struct SearchPhotosResponseDTOTests {
    @Test("Decodes a complete payload and validates fields and computed URLs")
    func decodesCompletePayload() throws {
        let dto = try decode(SearchPhotosResponseDTO.self, from: Fixtures.Photos.complete)

        #expect(dto.photos.total == 30)
        #expect(dto.photos.photo.count == 3)

        let first = dto.photos.photo[0]
        #expect(first.id == "123")
        #expect(first.title == "Sunset")
        #expect(first.datetaken == "2024-01-10 17:35:00")
        #expect(first.ownername == "alice")
        #expect(first.height_m == 480)
        #expect(first.width_m == 640)
        #expect(first.description?._content == "Beautiful sunset.")
        #expect(first.thumbnailURL?.absoluteString == "https://example.com/q.jpg")
        #expect(first.mediumURL?.absoluteString == "https://example.com/m.jpg")

        let second = dto.photos.photo[1]
        #expect(second.id == "456")
        #expect(second.title == "Forest")
        #expect(second.datetaken == nil)
        #expect(second.ownername == "bob")
        #expect(second.height_m == nil)
        #expect(second.width_m == 1024)
        #expect(second.description?._content == "")
        #expect(second.thumbnailURL?.absoluteString == "https://example.com/forest_q.jpg")
        #expect(second.mediumURL == nil)

        let third = dto.photos.photo[2]
        #expect(third.id == "789")
        #expect(third.title == "City")
        #expect(third.ownername == nil)
        #expect(third.description == nil)
        #expect(third.url_q == "not a url")
        #expect(third.thumbnailURL == nil)
        #expect(third.mediumURL?.absoluteString == "https://example.com/city_m.jpg")
    }

    @Test("Decodes minimal payload with only required fields present")
    @MainActor
    func decodesMinimalPayload() throws {
        let dto = try decode(SearchPhotosResponseDTO.self, from: Fixtures.Photos.minimal)

        #expect(dto.photos.total == 1)
        #expect(dto.photos.photo.count == 1)

        let p = dto.photos.photo[0]
        #expect(p.id == "1")
        #expect(p.title == "Only required")
        #expect(p.datetaken == nil)
        #expect(p.ownername == nil)
        #expect(p.url_q == nil)
        #expect(p.url_m == nil)
        #expect(p.height_m == nil)
        #expect(p.width_m == nil)
        #expect(p.description == nil)
        #expect(p.thumbnailURL == nil)
        #expect(p.mediumURL == nil)
    }

    @Test("Fails to decode when a required PhotoDTO field is missing")
    func failsWhenRequiredPhotoFieldMissing() async {
        #expect(throws: DecodingError.self) {
            _ = try decode(SearchPhotosResponseDTO.self, from: Fixtures.Photos.missingRequiredPhotoField)
        }
    }

    @Test("Fails to decode when photo field is missing")
    func failsWhenWrongTypeInPage() async {
        #expect(throws: DecodingError.self) {
            _ = try decode(SearchPhotosResponseDTO.self, from: Fixtures.Photos.wrongTypeInPage)
        }
    }

    @Test("DescriptionDTO Codable round-trip preserves content")
    @MainActor
    func descriptionRoundTrip() throws {
        let decoder = JSONDecoder()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let original = try decoder.decode(PhotoDTO.DescriptionDTO.self, from: Data(Fixtures.Photos.descriptionOnly.utf8))
        #expect(original._content == "Line 1\nLine 2 with <tags> & emojis 🚀")

        let encoded = try encoder.encode(original)
        let again = try decoder.decode(PhotoDTO.DescriptionDTO.self, from: encoded)
        #expect(again._content == original._content)
    }

    @Test("Sanity checks on pagination values")
    func pageSanityChecks() throws {
        let dto = try decode(SearchPhotosResponseDTO.self, from: Fixtures.Photos.complete)
        let response = dto.photos
        #expect(response.total >= response.photo.count)
    }
}
