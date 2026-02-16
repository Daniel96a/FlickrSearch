//
//  SearchPhotosSortOptionSection.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import SwiftUI

extension SearchPhotosSortOption {
    var sectionedOptionlabel: String {
        switch self {
        case .datePostedAsc:
            return "Oldest → Newest"
        case .datePostedDesc:
            return "Newest → Oldest"
        case .dateTakenAsc:
            return "Oldest → Newest"
        case .dateTakenDesc:
            return "Newest → Oldest"
        case .interestingnessAsc:
            return "Lowest → Highest"
        case .interestingnessDesc:
            return "Highest → Lowest"
        case .relevance:
            return "Relevance"
        }
    }

    var sectionedOptionAccessibilityLabel: String {
        sectionedOptionlabel.replacingOccurrences(of: "→", with: " to ")
    }
}

enum SearchPhotosSortOptionSection: String, CaseIterable {
    case datePosted = "Date Posted"
    case dateTaken = "Date Taken"
    case interestingness = "Interestingness"
    case other = "Other"

    var sortOptions: [SearchPhotosSortOption] {
        switch self {
        case .datePosted:
            return [
                .datePostedAsc,
                .datePostedDesc
            ]
        case .dateTaken:
            return [
                .dateTakenAsc,
                .dateTakenDesc
            ]
        case .interestingness:
            return [
                .interestingnessAsc,
                .interestingnessDesc
            ]
        case .other:
            return [
                .relevance
            ]
        }
    }
}
