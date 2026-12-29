//
//  SheetOptions.swift
//  FramesCommand
//
//  Created by JSilver on 11/17/26.
//

import Frames

struct SheetOptions: CommandOptions, Equatable {
    // MARK: - Property
    static let defaultColumns = 6

    static let rules = [
        OptionRule("-o", value: "<out.png>", help: "The PNG written."),
        OptionRule.fps,
        OptionRule.from,
        OptionRule.to,
        OptionRule.step,
        OptionRule(
            "--cols",
            value: "<n>",
            help: "The number of columns, or one per frame when there are fewer frames. Default: \(defaultColumns)."
        ),
        OptionRule(
            "--max",
            value: "<px>",
            help: "The most pixels a frame's longer side has on the sheet. A smaller frame is not enlarged. "
                + "Default: \(FrameExporter.defaultCellSide)."
        )
    ]
    static let positionals = [PositionalRule.frameSource]

    let source: String
    let fps: Double?
    let output: String
    let range: FrameSelection
    let maximumSide: Int
    let columns: Int

    // MARK: - Initializer
    init(_ arguments: ScannedArguments) throws {
        self.source = try arguments.requiredReference(at: 0)
        self.fps = try arguments.positiveNumber(of: "--fps")
        self.output = try arguments.requiredPath(of: "-o")
        self.range = try arguments.frameSelection()
        self.maximumSide = try arguments.integer(of: "--max") ?? FrameExporter.defaultCellSide
        self.columns = try arguments.integer(of: "--cols") ?? Self.defaultColumns
    }

    // MARK: - Public
    // MARK: - Private
}
