//
//  PhotoDetailView.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import SwiftUI

struct PhotoDetailView: View {
    let photo: Photo
    var body: some View {
        ScrollView {
            GeometryReader { proxy in
                AsyncImage(url: photo.imageURL, transaction: .init(animation: .easeInOut(duration: 0.2))) { phase in
                    Group {
                        switch phase {
                        case .empty:
                            ProgressView()
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            Text("Failed to  load image")
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .cornerRadius(8)
                    .scaleEffect(1)
                }
            }
            .frame(height: 400)
            .padding(.horizontal)
        }
        .navigationTitle(photo.title)
    }
}
