//
//  SearchView.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-12.
//

import SwiftUI

struct SearchView: View {
    @State private var viewModel: ViewModel

    // MARK: view state properties

    @State private var searchAnnouncement: String = ""
    @State private var layout: Layout = .list

    init(viewModel: ViewModel = .defaultViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ScrollViewReader { scrollProxy in
            NavigationStack {
                ZStack {
                    switch layout {
                    case .list:
                        ListView()
                    case .grid:
                        ScrollView {
                            Color.clear.frame(height: 0).id("top")
                            PhotosGridView(photos: viewModel.photos)
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .overlay {
                    if let term = viewModel.searchedTerm, viewModel.photos.isEmpty {
                        NoResultsView(searchTerm: term)
                    } else if viewModel.query.isEmpty {
                        ViewThatFits {
                            NoContentView()
                            ScrollView {
                                NoContentView()
                            }
                        }
                    }
                }
                .safeAreaInset(edge: .top) {
                    if viewModel.isFetching {
                        ProgressView()
                            .padding(8)
                            .glassEffect()
                            .padding(.top, 8)
                            .transition(.blurReplace().combined(with: .move(edge: .top)))
                            .accessibilityLabel("Loading...")
                    }
                }
                .safeAreaBar(edge: .bottom) {
                    BottomActionBarView()
                }
                .listStyle(.plain)
                .searchable(
                    text: $viewModel.query,
                    isPresented: $viewModel.searchFieldFocus,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: Text("Search for images")
                )
                .navigationBarTitleDisplayMode(.inline)
                .navigationTitle("Flickr Search")
                .navigationDestination(for: Photo.self) { photo in
                    PhotoDetailView(photo: photo)
                }
            }
            .animation(
                .default,
                value: [
                    viewModel.photos.count.description,
                    viewModel.isFetching.description,
                    viewModel.errorMessage?.description ?? "",
                    viewModel.searchFieldFocus.description,
                    viewModel.isSearching.description,
                    viewModel.searchedTerm ?? ""
                ]
            )
            .onChange(of: viewModel.sortedBy.id) {
                withAnimation {
                    scrollProxy.scrollTo("top")
                }
            }
            .task(id: viewModel.query + viewModel.sortedBy.id) {
                await viewModel.search()
            }
            .onChange(of: viewModel.photos) { _, photos in
                if photos.count > 0 {
                    searchAnnouncement = "Search result: \(photos.count) photos found"
                }
            }
            .onChange(
                of: searchAnnouncement,
                debounceFor: .seconds(1),
                perform: { announcement in
                    if !viewModel.query.isEmpty {
                        unsafe UIAccessibility.post(
                            notification: .announcement,
                            argument: announcement
                        )
                    }
                }
            )
        }
    }

    @ViewBuilder
    private func BottomActionBarView() -> some View {
        HStack {
            SortMenuButton()
                .lineLimit(1)

            Spacer()
            Picker(
                selection: $layout.animation(
                    .easeOut(
                        duration: 0.2
                    )
                )
            ) {
                ForEach(Layout.allCases, id: \.self) { layout in
                    Label {
                        Text(layout.rawValue)
                            .tag(layout)
                    } icon: {
                        Image(systemName: {
                            switch layout {
                            case .grid:
                                "grid"
                            case .list:
                                "list.bullet"
                            }
                        }())
                    }
                }
            } label: {
                Text("Choose layout")
            }
            .pickerStyle(.segmented)
            .frame(width: 200)
        }
        .padding()
    }

    @ViewBuilder
    private func ListView() -> some View {
        List {
            if let errorMessage = viewModel.errorMessage {
                ErrorAlertView(message: errorMessage)
                    .listRowSeparator(.hidden)
            }

            Section {
                ForEach(viewModel.photos) { photo in
                    NavigationLink(value: photo) {
                        PhotoListItemView(photo: photo)
                    }
                }
            } header: {
                if !viewModel.photos.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Results")
                            .font(.title2.bold())
                        Text("Showing \(viewModel.photos.count) images")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .id("top")
                }
            }
            .headerProminence(.increased)
        }
    }

    @ViewBuilder
    private func NoContentView() -> some View {
        if !viewModel.searchFieldFocus && viewModel.photos.isEmpty {
            VStack {
                ContentUnavailableView {
                    Text("Search for photos")
                } description: {
                    Text("Here you can search for photos")
                } actions: {
                    Button("Search", systemImage: "magnifyingglass") {
                        withAnimation {
                            viewModel.searchFieldFocus = true
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func NoResultsView(searchTerm: String) -> some View {
        ContentUnavailableView(
            "No photos found",
            systemImage: "magnifyingglass",
            description: Text(
                "Your search term \"**\(searchTerm)**\" gave no results. Try a different search term."
            )
        )
    }

    @ViewBuilder
    private func SortMenuButton() -> some View {
        Menu {
            Picker("Sort by", selection: $viewModel.sortedBy) {
                ForEach(SearchPhotosSortOptionSection.allCases, id: \.self) { section in
                    Section(section.rawValue) {
                        ForEach(section.sortOptions, id: \.self) { option in
                            Text(option.sectionedOptionlabel)
                                .accessibilityLabel(option.sectionedOptionAccessibilityLabel)
                                .tag(option)
                        }
                    }
                }
            }
            .pickerStyle(.segmented)
            .menuActionDismissBehavior(.enabled)
        } label: {
            Label {
                Text("Sorting")
            } icon: {
                Image(systemName: "arrow.up.arrow.down")
            }
            .labelStyle(.iconOnly)
            .padding()
            .tint(.primary)
            .glassEffect(in: .circle)
        }
        .menuStyle(.button)
        .accessibilityLabel("Sorted by: \(viewModel.sortedBy.pickerLabel)")
    }
}

private extension SearchView {
    enum Layout: String, CaseIterable {
        case list = "List"
        case grid = "Grid"
    }
}

#Preview {
    SearchView()
}
