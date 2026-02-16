//
//  UseCaseConfig.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import Foundation

public enum UseCaseConfig {
    static var defaultSearchUseCase: SearchPhotosUseCase {
        let apiKey = Bundle.main.object(forInfoDictionaryKey: "FLICKR_API_KEY") as? String ?? ""
        precondition(!apiKey.isEmpty, "⚠️ Set FLICKR_API_KEY in Info.plist")

        let client = URLSessionNetworkClient()
        let repo = FlickrPhotosRepository(client: client, apiKey: apiKey)
        let useCase = DefaultSearchPhotosUseCase(repository: repo)
        return useCase
    }
}
