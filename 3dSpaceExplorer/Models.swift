//
//  Models.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import Foundation
import RealityKit

// MARK: - Module

struct Module: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let scenarios: [Scenario]       // Ordered list
}

// MARK: - Scenario

struct Scenario: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let thumbnailImageName: String
    let content: ScenarioContent
}

enum ScenarioContent {
    case photo(PhotoScenarioContent)
    case video(VideoScenarioContent)
}

// MARK: - Photo Scenario
// Photo scenarios are always static — hotspots are informational only,
// they appear all at once and don't affect scoring.

struct PhotoScenarioContent {
    let imageName: String
    let hotspots: [Hotspot]
}

// MARK: - Video Scenario

struct VideoScenarioContent {
    let videoName: String
    let hotspotGroups: [HotspotGroup]
}

// MARK: - Hotspot Group
// A group is a set of hotspots that appear together.
// Static groups pause the video; timed groups appear within a time window.

struct HotspotGroup: Identifiable {
    let id: UUID
    let trigger: GroupTrigger
    let interaction: GroupInteraction
    let hotspots: [Hotspot]
}

// When the group appears
enum GroupTrigger {
    case staticPoint(TimeInterval)                          // Pause at this time, wait for interaction
    case timedWindow(start: TimeInterval, end: TimeInterval) // Appear between these times, disappear if missed
}

// How the group behaves on interaction
enum GroupInteraction {
    case informational                  // No scoring, video resumes after any interaction
    case correctIncorrect               // Paired hotspots, one correct one incorrect, first attempt counts
    case multipleChoice                 // Several options, one correct, first attempt counts
    case timedObservation               // Timed window, interacting = pass, missing = fail
}

// MARK: - Hotspot

struct Hotspot: Identifiable {
    let id: UUID
    let title: String
    let body: String
    let role: HotspotRole
    let visibility: HotspotVisibility
    let position: SIMD3<Float>
    let icon: String                    // SF Symbol name, ignored for hidden hotspots
}

// The role this hotspot plays in scoring
enum HotspotRole {
    case informational                  // No score impact
    case correct                        // Selecting this is the right answer
    case incorrect                      // Selecting this is the wrong answer
    case observation                    // Timed hotspot the user must spot and interact with
}

// Whether the hotspot beacon is shown or hidden
enum HotspotVisibility {
    case visible                        // Beacon shown, user taps it
    case hidden                         // No beacon, user must tap the area themselves
}

// MARK: - Multiple Choice Option
// Used when a group's interaction is .multipleChoice

struct ChoiceOption: Identifiable {
    let id: UUID
    let text: String
    let isCorrect: Bool
    let feedbackBody: String            // Shown after selection regardless of correct/incorrect
}

// MARK: - Hotspot Result (runtime scoring, not stored in model)

enum HotspotResult {
    case notAttempted
    case passed                         // Correct answer or timed observation interacted with in window
    case failed                         // Incorrect answer selected on first attempt
    case missed                         // Timed hotspot window expired without interaction
}

// MARK: - Hotspot State (runtime, not stored in model)

struct HotspotState: Identifiable {
    let hotspot: Hotspot
    var result: HotspotResult = .notAttempted
    var isFirstAttempt: Bool = true
    var id: UUID { hotspot.id }
    
    var isVisited: Bool {
        result != .notAttempted && result != .missed
    }
}

// MARK: - Scenario Result (runtime, built at completion)

struct ScenarioResult {
    let scenario: Scenario
    let hotspotStates: [HotspotState]
    
    var scorableHotspots: [HotspotState] {
        hotspotStates.filter { $0.hotspot.role != .informational }
    }
    
    var passed: Int {
        scorableHotspots.filter { $0.result == .passed }.count
    }
    
    var failed: Int {
        scorableHotspots.filter { $0.result == .failed }.count
    }
    
    var missed: Int {
        scorableHotspots.filter { $0.result == .missed }.count
    }
    
    var total: Int {
        scorableHotspots.count
    }
    
    var score: Double {
        guard total > 0 else { return 0 }
        return Double(passed) / Double(total)
    }
    
    var scorePercentage: Int {
        Int(score * 100)
    }
}
