//
//  SampleData.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import Foundation
import RealityKit

// MARK: - Sample Module

extension Module {
    static let sampleModule = Module(
        id: UUID(),
        title: "Ambulance Orientation",
        description: "Learn the layout of the ambulance and practice hazard identification on the road.",
        scenarios: [
            Scenario.photoScenario,
            Scenario.videoScenario
        ]
    )
}

// MARK: - Sample Scenarios

extension Scenario {
    static let sampleScenarios: [Scenario] = [
        photoScenario,
        videoScenario
    ]

    // MARK: - Photo Scenario
    // Pure informational — hotspots appear all at once, no scoring

    static let photoScenario = Scenario(
        id: UUID(),
        title: "Ambulance Equipment Familiarisation",
        description: "Explore the interior of the ambulance and learn about key equipment locations.",
        thumbnailImageName: "photo_thumb_placeholder",
        content: .photo(PhotoScenarioContent(
            imageName: "ambulance_360_placeholder",
            hotspots: [
                Hotspot(
                    id: UUID(),
                    title: "Defibrillator",
                    body: "The defibrillator is stored in the upper left compartment. Ensure it is charged and ready before every shift. Check electrode pads are within their use-by date.",
                    role: .informational,
                    visibility: .visible,
                    position: SIMD3<Float>(-4.0, 1.5, -6.0),
                    icon: "bolt.heart.fill"
                ),
                Hotspot(
                    id: UUID(),
                    title: "Oxygen Supply",
                    body: "The primary oxygen cylinder is located beneath the stretcher. Check the pressure gauge at the start of every shift - minimum safe pressure is 500 PSI.",
                    role: .informational,
                    visibility: .visible,
                    position: SIMD3<Float>(4.0, 0.5, -6.0),
                    icon: "lungs.fill"
                ),
                Hotspot(
                    id: UUID(),
                    title: "Drug Safe",
                    body: "Controlled drugs are stored in the locked safe. Two-person verification is required for access. Log all usage in the controlled drugs register immediately.",
                    role: .informational,
                    visibility: .visible,
                    position: SIMD3<Float>(0.0, -0.5, -8.0),
                    icon: "lock.fill"
                )
            ]
        ))
    )

    // MARK: - Video Scenario
    // Mix of group types to exercise all interaction modes

    static let videoScenario = Scenario(
        id: UUID(),
        title: "Identifying Hazards",
        description: "Follow an ambulance on a busy drive, identifying potential hazards and making the right decisions.",
        thumbnailImageName: "video_thumb_placeholder",
        content: .video(VideoScenarioContent(
            videoName: "ambulance_360_driveabout",
            hotspotGroups: [

                // 1. Correct/Incorrect decision point — static pause at 8s
                HotspotGroup(
                    id: UUID(),
                    trigger: .staticPoint(8.0),
                    interaction: .correctIncorrect,
                    hotspots: [
                        Hotspot(
                            id: UUID(),
                            title: "Reduce speed and cover the brake",
                            body: "Correct. A pedestrian near the kerb at a junction is a developing hazard. Reducing speed and covering the brake gives you more reaction time if they step out. Always anticipate, don't just react.",
                            role: .correct,
                            visibility: .visible,
                            position: SIMD3<Float>(-2.5, 0.5, -7.0),
                            icon: "checkmark.circle.fill"
                        ),
                        Hotspot(
                            id: UUID(),
                            title: "Maintain speed, sound the horn",
                            body: "Incorrect. Sounding the horn without reducing speed gives you no additional safety margin. Even on blue lights, you are responsible for the safety of all road users. A pedestrian may not hear or react to the horn in time.",
                            role: .incorrect,
                            visibility: .visible,
                            position: SIMD3<Float>(2.5, 0.5, -7.0),
                            icon: "xmark.circle.fill"
                        )
                    ]
                ),

                // 2. Informational static point — context after the hazard plays out
                HotspotGroup(
                    id: UUID(),
                    trigger: .staticPoint(18.0),
                    interaction: .informational,
                    hotspots: [
                        Hotspot(
                            id: UUID(),
                            title: "Hazard: Pedestrian stepping out",
                            body: "The pedestrian has stepped into the road without looking. At the speed you were travelling, stopping distance would have been approximately 12 metres. By covering the brake earlier, you were already prepared for this moment.",
                            role: .informational,
                            visibility: .visible,
                            position: SIMD3<Float>(0.0, 0.5, -7.0),
                            icon: "figure.walk.motion"
                        )
                    ]
                ),

                // 3. Timed visible observation — beacon shown, must tap within window
                HotspotGroup(
                    id: UUID(),
                    trigger: .timedWindow(start: 28.0, end: 35.0),
                    interaction: .timedObservation,
                    hotspots: [
                        Hotspot(
                            id: UUID(),
                            title: "Vehicle pulling out",
                            body: "A vehicle is emerging from a side road without signalling. You should have already begun to react before it fully entered your path.",
                            role: .observation,
                            visibility: .visible,
                            position: SIMD3<Float>(3.0, 0.5, -7.0),
                            icon: "car.fill"
                        )
                    ]
                ),

                // 4. Timed hidden observation — no beacon, user must spot and tap the area
                HotspotGroup(
                    id: UUID(),
                    trigger: .timedWindow(start: 45.0, end: 52.0),
                    interaction: .timedObservation,
                    hotspots: [
                        Hotspot(
                            id: UUID(),
                            title: "Child near parked cars",
                            body: "A child was visible between parked cars on the left. In an assessment context this hazard is unannounced — you are expected to identify and respond to it independently.",
                            role: .observation,
                            visibility: .hidden,
                            position: SIMD3<Float>(-3.5, 0.0, -7.0),
                            icon: "figure.child"
                        )
                    ]
                )
            ]
        ))
    )
}
