//
//  PhotoRowView.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import SwiftUI

struct PhotoListItemView: View {
    let photo: Photo

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            AsyncImage(url: photo.thumbnailURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .clipped()
                        .cornerRadius(8)
                case .failure:
                    Color.gray.opacity(0.2)
                        .overlay(Image(systemName: "photo.badge.exclamationmark.fill"))
                        .cornerRadius(8)
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 60, height: 60)

            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top) {
                        Text(photo.title.isEmpty ? "(Untitled)" : photo.title)
                            .font(.headline)
                            .lineLimit(1)
                        Spacer()
                        if let dateTaken = photo.dateTaken {
                            Text(dateTaken, format: .dateTime.year().month(.abbreviated).day(.defaultDigits).hour(.omitted).minute(.omitted))
                                .font(.caption)
                                .fixedSize()
                        }
                    }
                    VStack(alignment: .leading) {
                        if let dateTaken = photo.dateTaken {
                            Text(dateTaken, format: .dateTime.year().month(.abbreviated).day(.defaultDigits).hour(.omitted).minute(.omitted))
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .accessibilitySortPriority(1)
                        }

                        Text(photo.title.isEmpty ? "(Untitled)" : photo.title)
                            .font(.headline)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .accessibilitySortPriority(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Text(photo.description ?? "No description")
                    .font(.caption)
                    .lineLimit(2)

                if let owner = photo.ownerName {
                    HStack {
                        Image(systemName: "person")
                            .resizable()
                            .frame(width: 12, height: 12)
                            .accessibilityLabel("Owner")
                        Text(owner)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }

                if !photo.tags.isEmpty {
                    ScrollView(.horizontal) {
                        LazyHStack {
                            Text("Tags: ")
                                .font(.footnote)
                            ForEach(photo.tags, id: \.self) { tag in
                                let index = photo.tags.firstIndex(of: tag) ?? 0

                                Text(tag)
                                    .shadow(radius: 1)
                                    .foregroundStyle(Color.primary)
                                    .font(.caption)
                                    .padding(.vertical, 2)
                                    .padding(.horizontal, 4)
                                    .background(Color.fromIndex(index), in: RoundedRectangle(cornerRadius: 4))
                                    .lineLimit(1)
                                    .frame(maxWidth: 200)
                            }
                        }
                    }
                    .safeAreaInset(edge: .trailing) {
                        LinearGradient(colors: [.clear, Color(UIColor.systemBackground)], startPoint: .leading, endPoint: .trailing)
                            .frame(width: 20)
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private extension Color {
    /// Generates a visually distinct, stable color from an integer index.
    static func fromIndex(_ index: Int) -> Color {
        // golden ratio conjugate
        let goldenRatio = 0.618033988749895

        // wrap hue into [0, 1]
        let hue = fmod(Double(index) * goldenRatio, 1.3)

        // fixed saturation & brightness (tweak as desired)
        return Color(hue: hue, saturation: 0.85, brightness: 0.8)
    }
}

#Preview {
    List {
        PhotoListItemView(
            photo: .init(
                id: "1",
                title: "Ett foto",
                description: "En fin liten beskrivning",
                ownerName: "Daniel",
                dateTaken: .now,
                thumbnailURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                imageURL: URL(string: "https://live.staticflickr.com/2135/2222348125_f121baf4c6_q.jpg"),
                tags: ["Lifestyle", "Travel", "Nature"]
            )
        )
        .listRowSeparator(.hidden)
    }
    .listStyle(.plain)
}
