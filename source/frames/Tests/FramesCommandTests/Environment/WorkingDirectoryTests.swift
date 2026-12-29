//
//  WorkingDirectoryTests.swift
//  FramesCommandTests
//
//  Created by JSilver on 12/29/26.
//

import Testing

@testable import FramesCommand

@Suite("WorkingDirectory Tests")
struct WorkingDirectoryTests {
    // MARK: - Property
    private let sut = WorkingDirectory("/work/shoot")

    // MARK: - Initializer
    // MARK: - Test
    @Test("a relative path is taken from the directory, and an absolute or empty one stays as written", arguments: [
        ("take.mp4", "/work/shoot/take.mp4"),
        ("./a/take.mp4", "/work/shoot/a/take.mp4"),
        ("../take.mp4", "/work/take.mp4"),
        ("/abs/./take.mp4", "/abs/./take.mp4"),
        ("", "")
    ])
    func takesRelativePath(
        path: String,
        expected: String
    ) {
        // When, Then
        #expect(sut.path(path) == expected)
    }

    @Test("<pack>/<name> without a dot in its name is a pack's, and any other spelling but - a path", arguments: [
        ("-", "-"),
        ("house/intro", "house/intro"),
        ("./house/intro", "/work/shoot/house/intro"),
        ("house/intro.json", "/work/shoot/house/intro.json"),
        ("house/take.mp4", "/work/shoot/house/take.mp4"),
        ("../intro", "/work/intro"),
        ("intro", "/work/shoot/intro"),
        ("a/b/c", "/work/shoot/a/b/c"),
        ("/abs/intro.json", "/abs/intro.json")
    ])
    func readsReference(
        argument: String,
        expected: String
    ) {
        // When, Then
        #expect(sut.reference(argument) == expected)
    }

    // MARK: - Private
}
