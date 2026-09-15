//
//  PortraitStoreTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import Testing

@Suite("PortraitStore")
struct PortraitStoreTests {
    private let id = "L4RX-9FT"

    private func makeTemporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    }

    private func removeDirectory(_ directory: URL) {
        do {
            try FileManager.default.removeItem(at: directory)
        } catch {
            Issue.record("Cleaning up \(directory.path()) failed: \(error.localizedDescription)")
        }
    }

    private func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path(percentEncoded: false))
    }

    private func makeDirectory() throws -> URL {
        let directory = makeTemporaryDirectory()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    @Test("A portrait that was never stored reads back as nil")
    func missingPortraitReadsBackAsNil() async throws {
        let directory = try makeDirectory()
        defer { removeDirectory(directory) }
        let store = PortraitStore(directory: directory)

        #expect(await store.data(for: id) == nil)
    }

    @Test("Stored bytes read back unchanged from a file named for the person")
    func storedBytesReadBackUnchanged() async throws {
        let directory = try makeDirectory()
        defer { removeDirectory(directory) }
        let store = PortraitStore(directory: directory)
        let portrait = Data([0xFF, 0xD8, 0xFF, 0xE0])

        try await store.store(portrait, for: id)

        #expect(await store.data(for: id) == portrait)
        #expect(exists(directory.appending(path: "\(id).jpg")))
    }

    @Test("Storing creates the directory when it does not exist yet")
    func storingCreatesTheDirectoryOnDemand() async throws {
        let directory = makeTemporaryDirectory()
        defer { removeDirectory(directory) }
        let store = PortraitStore(directory: directory)
        #expect(!exists(directory))

        try await store.store(Data([0x01]), for: id)

        #expect(exists(directory))
    }

    @Test("Storing again for the same person replaces the earlier bytes")
    func storingAgainReplacesTheEarlierBytes() async throws {
        let directory = try makeDirectory()
        defer { removeDirectory(directory) }
        let store = PortraitStore(directory: directory)
        let replacement = Data([0x0A, 0x0B, 0x0C])

        try await store.store(Data([0x01, 0x02]), for: id)
        try await store.store(replacement, for: id)

        #expect(await store.data(for: id) == replacement)
    }

    @Test("Removing a stored portrait deletes the file and it reads back as nil")
    func removingAStoredPortraitDeletesTheFile() async throws {
        let directory = try makeDirectory()
        defer { removeDirectory(directory) }
        let store = PortraitStore(directory: directory)
        try await store.store(Data([0x01]), for: id)

        try await store.remove(for: id)

        #expect(await store.data(for: id) == nil)
        #expect(!exists(directory.appending(path: "\(id).jpg")))
    }

    @Test("Removing a portrait that was never stored does not throw")
    func removingAPortraitThatWasNeverStoredDoesNotThrow() async throws {
        let directory = try makeDirectory()
        defer { removeDirectory(directory) }
        let store = PortraitStore(directory: directory)

        try await store.remove(for: id)
    }
}
