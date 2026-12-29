//
//  ArgumentScannerTests.swift
//  FramesCommandTests
//
//  Created by JSilver on 11/17/26.
//

import Testing

@testable import FramesCommand

@Suite("ArgumentScanner Tests")
struct ArgumentScannerTests {
    // MARK: - Property
    private let sut = ArgumentScanner(command: "render", rules: RenderOptions.rules, positionals: RenderOptions.positionals, directory: WorkingDirectory("/work"))

    // MARK: - Initializer
    // MARK: - Test
    @Test(
        "positional arguments, option values and flags are told apart in any order, and - is a positional argument",
        arguments: [
            (["/abs/doc.json", "-o", "/abs/out.mov"], "/abs/doc.json", "/abs/out.mov", nil),
            (["-o", "/abs/out.mov", "-", "--deliver", "/abs/out.mp4"], "-", "/abs/out.mov", "/abs/out.mp4")
        ]
    )
    func scansArguments(
        arguments: [String],
        document: String,
        output: String,
        delivery: String?
    ) throws {
        // Given, When
        let options = try RenderOptions(sut.scan(arguments))

        // Then
        #expect(options.document == document)
        #expect(options.output == output)
        #expect(options.delivery == delivery)
        #expect(options.arguments == nil)
    }

    @Test("a flag is set only when it is given")
    func scansFlag() throws {
        // Given
        let sut = ArgumentScanner(command: "timeline", rules: TimelineOptions.rules, positionals: TimelineOptions.positionals, directory: WorkingDirectory("/work"))

        // When
        let machine = try TimelineOptions(sut.scan(["/abs/doc.json", "--json"]))
        let text = try TimelineOptions(sut.scan(["/abs/doc.json"]))

        // Then
        #expect(machine.isMachineOutput)
        #expect(!text.isMachineOutput)
    }

    @Test(
        "an unknown option, a missing value, a repeated option, an extra argument and a relative path stop, naming the command",
        arguments: [
            (["/abs/doc.json", "--fps", "30"], #"render: unknown option "--fps". Allowed: -o, --at, --deliver, --args, --report, --progress"#),
            (
                ["/abs/doc.json", "--reprot", "/abs/run.json"],
                #"render: unknown option "--reprot". Allowed: -o, --at, --deliver, --args, --report, --progress. Did you mean "--report"?"#
            ),
            (
                ["/abs/doc.json", "--prog", "none"],
                #"render: unknown option "--prog". Allowed: -o, --at, --deliver, --args, --report, --progress. Did you mean "--progress"?"#
            ),
            (["/abs/doc.json", "-x"], #"render: unknown option "-x". Allowed: -o, --at, --deliver, --args, --report, --progress"#),
            (["/abs/doc.json", "-o"], "render: -o takes a value, <out.mov | out.mp4 | out.png>"),
            (["/abs/doc.json", "-o", "/abs/a.mov", "-o", "/abs/b.mov"], "render: -o is given more than once"),
            (["/abs/doc.json", "/abs/other.json", "-o", "/abs/a.mov"], #"render: unexpected argument "/abs/other.json""#),
            (["/abs/doc.json"], "render: missing -o <out.mov | out.mp4 | out.png>"),
            (["-o", "/abs/a.mov"], "render: missing <document.json>"),
            (["/abs/doc.json", "-o", ""], #"render: -o "" is not a path"#)
        ]
    )
    func stopsOnBadArguments(
        arguments: [String],
        message: String
    ) {
        // Given, When, Then
        let error = #expect(throws: CommandError.self) { try RenderOptions(sut.scan(arguments)) }
        #expect(error?.description == message)
    }

    @Test("a relative path is taken from the directory frames runs in, and an absolute one stays as it is")
    func takesRelativePaths() throws {
        // Given
        let arguments = ["edit.json", "-o", "out/a.mov", "--deliver", "./a.mp4", "--args", "../args.json", "--report", "/abs/r.json"]

        // When
        let options = try RenderOptions(sut.scan(arguments))

        // Then
        #expect(options.document == "/work/edit.json" && options.output == "/work/out/a.mov")
        #expect(options.delivery == "/work/a.mp4" && options.arguments == "/args.json" && options.report == "/abs/r.json")
    }

    @Test("a command that takes no options says so when it is given one")
    func stopsOnOptionOfCommandWithoutOptions() {
        // Given
        let sut = ArgumentScanner(command: "packs", rules: PacksOptions.rules, positionals: PacksOptions.positionals, directory: WorkingDirectory("/work"))

        // When, Then
        let error = #expect(throws: CommandError.self) { try sut.scan(["--json"]) }
        #expect(error?.description == #"packs: unknown option "--json". It takes no options"#)
    }

    // MARK: - Private
}
