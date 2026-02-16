//
//  SortOption.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

enum SearchPhotosSortOption: String, CaseIterable, Identifiable {
    case datePostedAsc = "date-posted-asc"
    case datePostedDesc = "date-posted-desc"
    case dateTakenAsc = "date-taken-asc"
    case dateTakenDesc = "date-taken-desc"
    case interestingnessDesc = "interestingness-desc"
    case interestingnessAsc = "interestingness-asc"
    case relevance

    var id: String { rawValue }

    var apiParamValue: String { rawValue }
    var apiParamName: String { "sort" }
}
