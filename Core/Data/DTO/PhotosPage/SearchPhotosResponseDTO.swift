//
//  SearchPhotosResponseDTO.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation

struct SearchPhotosResponseDTO: Decodable, Sendable {
    let photos: PhotosPageDTO
}
