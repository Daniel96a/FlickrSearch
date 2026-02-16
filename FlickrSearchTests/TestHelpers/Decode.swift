//
//  Decode.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import Foundation

func decode<T: Decodable>(_ type: T.Type, from json: String) throws -> T {
    let data = Data(json.utf8)
    let decoder = JSONDecoder()
    return try decoder.decode(T.self, from: data)
}
