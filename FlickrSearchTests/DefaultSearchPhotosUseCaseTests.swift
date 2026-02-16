//
//  PhotosRepository.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

@testable import FlickrSearch
import Foundation
import Testing

@Suite("DefaultSearchPhotosUseCase")
struct DefaultSearchPhotosUseCaseTests {
    @Test("Forwards parameters to repository and returns photos on success")
    func forwardsAndReturns() async throws {
        let repo = PhotosRepositoryFake()
        await repo.set(.success(.sample(count: 2)))
        let searchUseCase = DefaultSearchPhotosUseCase(repository: repo)

        let photos = try await searchUseCase.execute(
            query: "stockholm",
            page: 3,
            perPage: 40,
            sortOption: .datePostedDesc
        )

        #expect(photos.count == 2)

        let calls = await repo.calls
        #expect(calls.count == 1)
        let call = calls[0]
        #expect(call.text == "stockholm")
        #expect(call.page == 3)
        #expect(call.perPage == 40)
        #expect(call.sortOption == .datePostedDesc)
    }

    @Test("Uses default sortOption = .relevance when not provided")
    func defaultSortOptionIsRelevance() async throws {
        let repo = PhotosRepositoryFake()
        await repo.set(.success(.sample(count: 1)))
        let searchUseCase = DefaultSearchPhotosUseCase(repository: repo)

        _ = try await searchUseCase.execute(
            query: "sunset",
            page: 1,
            perPage: 20
        )

        let calls = await repo.calls
        #expect(calls.count == 1)
        #expect(calls[0].sortOption == .relevance)
    }

    @Test("Propagates repository errors")
    func propagatesErrors() async {
        let repo = PhotosRepositoryFake()
        await repo.set(.failure(StubError.backend))
        let searchUseCase = DefaultSearchPhotosUseCase(repository: repo)

        await #expect(throws: StubError.self) {
            _ = try await searchUseCase.execute(
                query: "cats",
                page: 1,
                perPage: 10,
                sortOption: .relevance
            )
        }
    }

    @Test("Pagination arguments are forwarded unchanged")
    func paginationForwarding() async throws {
        let repo = PhotosRepositoryFake()
        await repo.set(.success(.sample(count: 0)))
        let searchUseCase = DefaultSearchPhotosUseCase(repository: repo)

        _ = try await searchUseCase.execute(
            query: "nature",
            page: 5,
            perPage: 100,
            sortOption: .relevance
        )

        let calls = await repo.calls
        #expect(calls.count == 1)
        #expect(calls[0].page == 5)
        #expect(calls[0].perPage == 100)
    }

    @Test("Concurrency: multiple calls are allowed and captured")
    func concurrencyMultipleCalls() async throws {
        let repo = PhotosRepositoryFake()
        await repo.set(.success(.sample(count: 1)), latency: 0.01)
        let searchUseCase = DefaultSearchPhotosUseCase(repository: repo)

        async let a = searchUseCase.execute(
            query: "q1",
            page: 1,
            perPage: 10,
            sortOption: .relevance
        )
        async let b = searchUseCase.execute(
            query: "q2",
            page: 2,
            perPage: 20,
            sortOption: .dateTakenAsc
        )

        let (ra, rb) = try await (a, b)

        #expect(ra.count == 1)
        #expect(rb.count == 1)

        let calls = await repo.calls
        #expect(calls.count == 2)
        #expect(Set(calls.map(\.text)) == Set(["q1", "q2"]))
    }
}
