//
//  PortraitStore.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

actor PortraitStore {
    private let directory: URL

    init(directory: URL) {
        self.directory = directory
    }

    static var defaultDirectory: URL {
        get throws {
            let base = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                   appropriateFor: nil, create: true)
            return base.appending(path: "Portraits")
        }
    }

    func data(for id: String) -> Data? {
        do {
            return try Data(contentsOf: fileURL(for: id))
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return nil
        } catch {
            Log.storage.error("Reading portrait \(id) failed: \(error.localizedDescription)")
            return nil
        }
    }

    func store(_ data: Data, for id: String) throws {
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: fileURL(for: id), options: .atomic)
        } catch {
            Log.storage.error("Writing portrait \(id) failed: \(error.localizedDescription)")
            throw AppError.storage
        }
    }

    func remove(for id: String) throws {
        let url = fileURL(for: id)
        guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { return }
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            Log.storage.error("Removing portrait \(id) failed: \(error.localizedDescription)")
            throw AppError.storage
        }
    }

    private func fileURL(for id: String) -> URL {
        directory.appending(path: "\(id).jpg")
    }
}
