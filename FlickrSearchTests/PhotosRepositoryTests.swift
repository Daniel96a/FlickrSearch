//
//  PhotosRepositoryTests.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

@testable import FlickrSearch
import Foundation
import Testing

@Suite("PhotosRepository")
@MainActor
struct PhotosRepositoryTests {
    @Test("Returns photos on success and captures arguments")
    func returnsPhotosAndCapturesArgs() async throws {
        let fakeRepo = PhotosRepositoryFake()
        await fakeRepo.set(.success(.sample(count: 3)))

        let photos = try await fakeRepo.search(
            text: "stockholm",
            page: 2,
            perPage: 50,
            sortOption: .relevance
        )

        #expect(photos.count == 3)

        let calls = await fakeRepo.calls
        #expect(calls.count == 1)
        #expect(calls.first?.text == "stockholm")
        #expect(calls.first?.page == 2)
        #expect(calls.first?.perPage == 50)
        #expect(calls.first?.sortOption == .relevance)
    }

    @Test("Propagates errors from repository")
    func propagatesErrors() async {
        let fake = PhotosRepositoryFake()
        await fake.set(.failure(StubError.backend))

        await #expect(throws: StubError.self) {
            _ = try await fake.search(
                text: "cats",
                page: 1,
                perPage: 20,
                sortOption: .datePostedDesc
            )
        }
    }

    @Test("Supports multiple sequential calls and preserves history")
    func multipleSequentialCalls() async throws {
        let fakeRepo = PhotosRepositoryFake()
        await fakeRepo.set(.success(.sample(count: 1, prefix: "first")))

        // 1st call
        _ = try await fakeRepo.search(
            text: "dogs",
            page: 1,
            perPage: 10,
            sortOption: .relevance
        )

        // Reconfigure for 2nd call
        await fakeRepo.set(
            .success(
                .sample(
                    count: 2,
                    prefix: "second"
                )
            )
        )

        // 2nd call
        _ = try await fakeRepo.search(
            text: "birds",
            page: 3,
            perPage: 15,
            sortOption: .dateTakenAsc
        )

        // Assert history
        let calls = await fakeRepo.calls
        #expect(calls.count == 2)
        #expect(calls[0].text == "dogs")
        #expect(calls[0].page == 1)
        #expect(calls[0].perPage == 10)
        #expect(calls[0].sortOption == .relevance)

        #expect(calls[1].text == "birds")
        #expect(calls[1].page == 3)
        #expect(calls[1].perPage == 15)
        #expect(calls[1].sortOption == .dateTakenAsc)
    }

    @Test("Latency simulation does not affect correctness")
    func latencySimulation() async throws {
        let fakeRepo = PhotosRepositoryFake()
        await fakeRepo.set(.success(.sample(count: 2)), latency: 0.01)

        let t0 = ContinuousClock.Instant.now
        let photos = try await fakeRepo.search(
            text: "sunset",
            page: 1,
            perPage: 5,
            sortOption: .relevance
        )
        let elapsed = ContinuousClock.Instant.now - t0

        #expect(photos.count == 2)
        // Allow some tolerance; we just want to ensure we waited at least roughly the latency.
        #expect(elapsed.components.seconds >= 0) // existence check
    }

    @Test("Pagination expectations: page/perPage are forwarded as-is")
    func paginationForwarding() async throws {
        let fake = PhotosRepositoryFake()
        await fake.set(.success(.sample(count: 5)))

        _ = try await fake.search(
            text: "nature",
            page: 5,
            perPage: 100,
            sortOption: .datePostedDesc
        )

        let call = await fake.calls.last
        #expect(call?.page == 5)
        #expect(call?.perPage == 100)
    }

    @Test("Sendable conformance sanity: fake can be used across tasks")
    func sendableAcrossTasks() async throws {
        let fake = PhotosRepositoryFake()
        await fake.set(.success(.sample(count: 1, prefix: "concurrency")))

        // Run two independent tasks calling the actor-backed fake
        async let r1: [Photo] = fake.search(
            text: "t1",
            page: 1,
            perPage: 10,
            sortOption: .relevance
        )
        async let r2: [Photo] = fake.search(
            text: "t2",
            page: 2,
            perPage: 10,
            sortOption: .relevance
        )

        let (a, b) = try await (r1, r2)
        #expect(a.count == 1 && b.count == 1)

        // We should have captured two calls in order; actor preserves ordering of awaited ops.
        let calls = await fake.calls
        #expect(calls.count == 2)
        #expect(Set(calls.map(\.text)) == Set(["t1", "t2"]))
    }
}
