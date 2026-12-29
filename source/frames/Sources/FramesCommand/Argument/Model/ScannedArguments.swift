//
//  ScannedArguments.swift
//  FramesCommand
//
//  Created by JSilver on 11/17/26.
//

import Frames

// A command's arguments sorted into its positional arguments, the values of its options and the flags it was given,
// with the rules they were scanned by, so what is missing is named as usage writes it. Times and numbers are decimals,
// and a value that is not one, or is not finite, stops naming its option.
struct ScannedArguments: Equatable, Sendable {
    // MARK: - Property
    let command: String
    private let placeholders: [String]
    private let rules: [OptionRule]
    private let positionals: [String]
    private let values: [String: String]
    private let flags: Set<String>
    private let directory: WorkingDirectory

    // MARK: - Initializer
    init(
        command: String,
        placeholders: [String],
        rules: [OptionRule],
        positionals: [String],
        values: [String: String],
        flags: Set<String>,
        directory: WorkingDirectory
    ) {
        self.command = command
        self.placeholders = placeholders
        self.rules = rules
        self.positionals = positionals
        self.values = values
        self.flags = flags
        self.directory = directory
    }

    // MARK: - Public
    func positional(at index: Int) -> String? {
        positionals.indices.contains(index) ? positionals[index] : nil
    }

    func requiredPositional(at index: Int) throws -> String {
        guard let argument = positional(at: index) else {
            let placeholder = placeholders.indices.contains(index) ? placeholders[index] : "an argument"
            throw CommandError.missingArgument(command: command, placeholder: placeholder)
        }

        return argument
    }

    func requiredPositionalPath(at index: Int) throws -> String {
        try absolutePath(try requiredPositional(at: index), of: placeholders[index])
    }

    // A document or a medium: a pack template as `<pack>/<name>`, `-`, or an absolute path.
    func requiredReference(at index: Int) throws -> String {
        directory.reference(try requiredPositional(at: index))
    }

    func reference(at index: Int) -> String? {
        positional(at: index).map(directory.reference)
    }

    func value(of option: String) -> String? {
        values[option]
    }

    func requiredValue(of option: String) throws -> String {
        guard let value = values[option] else {
            let placeholder = rules.first { $0.name == option }?.value
            throw CommandError.missingOption(command: command, option: option, placeholder: placeholder)
        }

        return value
    }

    func path(of option: String) throws -> String? {
        guard values[option] != nil else { return nil }

        return try requiredPath(of: option)
    }

    func requiredPath(of option: String) throws -> String {
        try absolutePath(try requiredValue(of: option), of: option)
    }

    func isSet(_ flag: String) -> Bool {
        flags.contains(flag)
    }

    // Seconds.
    func time(of option: String) throws -> Double? {
        guard values[option] != nil else { return nil }

        return try requiredTime(of: option)
    }

    func requiredTime(of option: String) throws -> Double {
        let value = try requiredValue(of: option)
        guard let time = number(value) else { throw invalidValue(of: option, value, expected: "a number of seconds") }

        return time
    }

    // Seconds separated by commas, as `0.5,1,2.25`.
    func requiredTimes(of option: String) throws -> [Double] {
        let value = try requiredValue(of: option)
        let times = value.split(separator: ",", omittingEmptySubsequences: false).map { number(String($0)) }
        guard !times.contains(nil) else {
            throw invalidValue(of: option, value, expected: "seconds separated by commas")
        }

        return times.compactMap(\.self)
    }

    func integer(of option: String) throws -> Int? {
        guard let value = values[option] else { return nil }
        guard let integer = Int(value) else { throw invalidValue(of: option, value, expected: "a whole number") }

        return integer
    }

    // A whole number from 1, the number of a page of a PDF.
    func page(of option: String) throws -> Int? {
        guard let value = values[option] else { return nil }
        guard let page = Int(value), page >= 1 else {
            throw invalidValue(of: option, value, expected: "a whole number from 1")
        }

        return page
    }

    // A number above 0, fractions allowed.
    func positiveNumber(of option: String) throws -> Double? {
        guard let value = values[option] else { return nil }
        guard let number = number(value), number > 0 else {
            throw invalidValue(of: option, value, expected: "a number above 0")
        }

        return number
    }

    // `x,y`.
    func requiredPoint(of option: String) throws -> Point {
        let value = try requiredValue(of: option)
        let coordinates = value.split(separator: ",", omittingEmptySubsequences: false).map { number(String($0)) }
        guard coordinates.count == 2, let horizontal = coordinates[0], let vertical = coordinates[1] else {
            throw invalidValue(of: option, value, expected: "x,y")
        }

        return Point(x: horizontal, y: vertical)
    }

    // One of the values' names, as `--quality high`.
    func choice<Value: RawRepresentable & CaseIterable>(
        of option: String
    ) throws -> Value? where Value.RawValue == String {
        guard let value = values[option] else { return nil }
        guard let choice = Value(rawValue: value) else {
            let names = Value.allCases.map(\.rawValue)
            let hint = NameHint.suggestion(for: value, among: names)
            throw invalidValue(of: option, value, expected: "one of \(names.joined(separator: ", "))\(hint)")
        }

        return choice
    }

    // `x,y,w,h`, its width and height above 0.
    func rectangle(of option: String) throws -> Rectangle? {
        guard let value = values[option] else { return nil }
        let numbers = value.split(separator: ",", omittingEmptySubsequences: false).compactMap { number(String($0)) }
        guard
            numbers.count == 4,
            value.filter({ $0 == "," }).count == 3,
            numbers[2] > 0,
            numbers[3] > 0
        else {
            throw invalidValue(of: option, value, expected: "x,y,w,h with a width and a height above 0")
        }

        return Rectangle(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3])
    }

    // The frames `--from`, `--to` and `--step` give.
    func frameSelection() throws -> FrameSelection {
        FrameSelection(
            from: try time(of: "--from"),
            to: try time(of: "--to"),
            step: try frameStep(of: "--step")
        )
    }

    // MARK: - Private
    private func absolutePath(
        _ path: String,
        of option: String
    ) throws -> String {
        guard !path.isEmpty else { throw invalidValue(of: option, path, expected: "a path") }

        return directory.path(path)
    }

    private func number(_ text: String) -> Double? {
        guard let number = Double(text), number.isFinite else { return nil }

        return number
    }

    // A number of seconds, or the word `frame`.
    private func frameStep(of option: String) throws -> FrameStep? {
        guard let value = values[option] else { return nil }
        guard value != "frame" else { return .frame }
        guard let seconds = number(value) else {
            throw invalidValue(of: option, value, expected: "a number of seconds or frame")
        }

        return .seconds(seconds)
    }

    private func invalidValue(
        of option: String,
        _ value: String,
        expected: String
    ) -> CommandError {
        CommandError.invalidValue(command: command, option: option, value: value, expected: expected)
    }
}
