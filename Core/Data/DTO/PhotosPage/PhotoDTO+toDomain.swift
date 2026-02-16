
//  File.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import Foundation
internal import UIKit

extension PhotoDTO {
    func toDomain() -> Photo {
        let date: Date? = {
            guard let datetaken else { return nil }
            let fmt = DateFormatter()
            fmt.locale = .init(identifier: "en_US_POSIX")
            fmt.dateFormat = "yyyy-MM-dd HH:mm:ss"
            return fmt.date(from: datetaken)
        }()

        let description: String? = {
            guard let description = self.description?._content,
                  !description.isEmpty else { return nil }

            return description
        }()

        return Photo(
            id: id,
            title: title,
            description: description?.htmlStripped(),
            ownerName: ownername,
            dateTaken: date,
            thumbnailURL: thumbnailURL,
            imageURL: mediumURL,
            tags: tags?.split(separator: " ").map(String.init) ?? []
        )
    }
}

private extension String {
    // TODO: Create tests for this function and perhaps improve this html stripping
    func htmlStripped() -> String {
        let noTags = self.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
        return noTags.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
