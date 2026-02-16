//
//  Fixtures.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

// MARK: - Fixtures

enum Fixtures {
    enum Photos {
        static let complete = """
        {
          "photos": {
            "page": 2,
            "pages": 10,
            "perpage": 3,
            "total": 30,
            "photo": [
              {
                "id": "123",
                "title": "Sunset",
                "datetaken": "2024-01-10 17:35:00",
                "datetakengranularity": 0,
                "ownername": "alice",
                "url_q": "https://example.com/q.jpg",
                "url_m": "https://example.com/m.jpg",
                "height_m": 480,
                "width_m": 640,
                "description": { "_content": "Beautiful sunset." }
              },
              {
                "id": "456",
                "title": "Forest",
                "datetaken": null,
                "datetakengranularity": 6,
                "ownername": "bob",
                "url_q": "https://example.com/forest_q.jpg",
                "url_m": null,
                "height_m": null,
                "width_m": 1024,
                "description": { "_content": "" }
              },
              {
                "id": "789",
                "title": "City",
                "datetaken": "2023-12-01 21:00:00",
                "datetakengranularity": 0,
                "ownername": null,
                "url_q": "not a url",
                "url_m": "https://example.com/city_m.jpg",
                "height_m": 720,
                "width_m": 1280,
                "description": null
              }
            ]
          }
        }
        """

        static let minimal = """
        {
          "photos": {
            "page": 1,
            "pages": 1,
            "perpage": 1,
            "total": 1,
            "photo": [
              {
                "id": "1",
                "title": "Only required"
              }
            ]
          }
        }
        """

        static let missingRequiredPhotoField = """
        {
          "photos": {
            "page": 1,
            "pages": 1,
            "perpage": 1,
            "total": 1,
            "photo": [
              {
                "title": "Missing ID"
              }
            ]
          }
        }
        """

        static let wrongTypeInPage = """
        {
          "photos": {
            "page": 1,
            "pages": "ten",
            "perpage": 3,
            "total": 30,
            "photo": null
          }
        }
        """

        static let descriptionOnly = """
        { "_content": "Line 1\\nLine 2 with <tags> & emojis 🚀" }
        """
    }
}
