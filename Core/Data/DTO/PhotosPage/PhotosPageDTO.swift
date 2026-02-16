//
//  PhotosPageDTO.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

struct PhotosPageDTO: Decodable, Sendable {
    let total: Int
    let photo: [PhotoDTO]
}
