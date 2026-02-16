//
//  PhotosGrid.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import SwiftUI

struct PhotosGridView: View {
    let photos: [Photo]

    var body: some View {
        LazyVGrid(
            columns: Array(
                repeating: GridItem(
                    .adaptive(
                        minimum: .infinity,
                        maximum: .infinity
                    ),
                    spacing: 4,
                    alignment: .center
                ),
                count: 2
            ),
            spacing: 4
        ) {
            ForEach(photos) { photo in
                NavigationLink(value: photo) {
                    AsyncImage(url: photo.thumbnailURL) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        ZStack {
                            Color.secondary.opacity(0.3)
                            ProgressView()
                        }
                    }
                }
            }
            .frame(
                height: 200,
            )
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .scaleEffect(1)
        }
        .padding(.horizontal, 4)
    }
}

#Preview {
    ScrollView {
        PhotosGridView(photos: [
            .init(
                id: "1",
                title: "Ett foto",
                description: "En fin liten beskrivning",
                ownerName: "Daniel",
                dateTaken: .now,
                thumbnailURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                imageURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                tags: ["Lifestyle", "Travel", "Nature"]
            ),
            .init(
                id: "2",
                title: "Ett annat foto",
                description: "En fin liten beskrivning",
                ownerName: "Daniel",
                dateTaken: .now,
                thumbnailURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                imageURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                tags: ["Lifestyle", "Travel", "Nature"]
            ),
            .init(
                id: "3",
                title: "Ett tredje foto",
                description: "En fin liten beskrivning",
                ownerName: "Daniel",
                dateTaken: .now,
                thumbnailURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                imageURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                tags: ["Lifestyle", "Travel", "Nature"]
            )
        ])
    }
}
