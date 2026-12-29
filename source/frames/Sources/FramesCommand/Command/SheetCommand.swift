//
//  SheetCommand.swift
//  FramesCommand
//
//  Created by JSilver on 11/17/26.
//

import Frames

// Lays the frames of a video, an image sequence or a document over a range out on one PNG, each labelled with its time.
struct SheetCommand: Command {
    // MARK: - Property
    let name = "sheet"
    let synopsis = "<video | image sequence | document.json> -o <out.png> [--fps <rate>] [--from <t>] [--to <t>] "
        + "[--step 1|frame] "
        + "[--cols \(SheetOptions.defaultColumns)] [--crop <x,y,w,h>] [--max \(FrameExporter.defaultCellSide)]"
    let summary = "Lays frames out in one PNG, each labelled with its time and scaled down where its longer side "
        + "is over --max, left to right in columns, then top to bottom. A document gives its frames at sequence times "
        + "as still draws them, and a video or an image sequence the frames shown at media times, or with "
        + "--step frame every frame once. With --crop each shows the same region of its frame."

    // MARK: - Initializer
    init() { }

    // MARK: - Lifecycle
    func run(
        _ options: SheetOptions,
        in context: CommandContext
    ) throws {
        let source = try context.frameSource(FrameSourceArgument(options.source), fps: options.fps, command: name)

        try context.exporter.sheet(
            source,
            range: options.range,
            crop: options.crop,
            maximumSide: options.maximumSide,
            columns: options.columns,
            labelFace: try context.labelFace(),
            to: options.output
        )
        try context.reportWritten(options.output)
    }

    // MARK: - Public
    // MARK: - Private
}
