//
//  SearchPhotoSortOption+menuLabel.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

extension SearchPhotosSortOption {
    var pickerLabel: String {
        switch self {
        case .datePostedAsc: return "Date posted - ascending"
        case .datePostedDesc: return "Date posted - descending"
        case .dateTakenAsc: return "Date taken - ascending"
        case .dateTakenDesc: return "Date taken - descending"
        case .interestingnessDesc: return "Interestingness - descending"
        case .interestingnessAsc: return "Interestingness - ascending"
        case .relevance: return "Relevance"
        }
    }
}
