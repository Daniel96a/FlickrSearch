//
//  PhotoDTO.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

struct PhotoDTO: Decodable, Sendable {
    let id: String
    let title: String
    let datetaken: String?
    let ownername: String?
    let url_q: String?
    let url_m: String?
    let height_m: Int?
    let width_m: Int?
    let description: DescriptionDTO?
    let tags: String?

    var thumbnailURL: URL? {
        url_q?.toValidURL()
    }

    var mediumURL: URL? {
        url_m?.toValidURL()
    }

    struct DescriptionDTO: Codable {
        let _content: String
    }
}

private extension String {
    func toValidURL() -> URL? {
        guard starts(with: "https://") else {
            return nil
        }
        return URL(string: self)
    }
}
