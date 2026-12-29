//
//  FrameStep.swift
//  Frames
//
//  Created by JSilver on 11/28/26.
//

// How `extract` and `sheet` step over a range (FRAMES-32): by a step in seconds, to the frame shown at each time, or with
// `--step frame` by the frames themselves, to every frame whose own time lies in the range once.
package enum FrameStep: Equatable, Sendable {
    case seconds(Double)
    case frame
}
