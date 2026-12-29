//
//  WorkingDirectory.swift
//  FramesCommand
//
//  Created by JSilver on 12/29/26.
//

import Foundation
import Frames

// The directory frames runs in, which a relative path on the command line is taken from. Past the command line every
// path is absolute.
struct WorkingDirectory: Equatable, Sendable {
    // MARK: - Property
    private let url: URL

    // MARK: - Initializer
    init(_ path: String) {
        self.url = URL(fileURLWithPath: path, isDirectory: true)
    }

    // MARK: - Public
    // An absolute path stays as it is written, and so does an empty one, which names nothing.
    func path(_ path: String) -> String {
        guard !path.isEmpty, !path.hasPrefix("/") else { return path }

        return URL(fileURLWithPath: path, relativeTo: url).standardizedFileURL.path
    }

    // What an argument that takes a pack's name, a path or `-` names: `<pack>/<name>` whose name holds no `.` and `-`
    // as they are written, and any other spelling as a path. The spelling alone decides, whatever files there are.
    func reference(_ argument: String) -> String {
        if argument == "-" { return argument }
        if case let .pack(_, name) = PackReference(argument), !name.contains(".") { return argument }

        return path(argument)
    }

    // MARK: - Private
}
