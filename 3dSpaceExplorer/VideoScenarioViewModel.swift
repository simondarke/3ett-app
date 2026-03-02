//
//  VideoScenarioViewModel.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI
import RealityKit
import AVFoundation
import Combine

@MainActor
class VideoScenarioViewModel: ObservableObject {
    
    // MARK: - Published State
    @Published var showingPanel: Bool = false
    @Published var selectedHotspot: Hotspot? = nil
    @Published var activeGroupId: UUID? = nil
    @Published var hotspotStates: [UUID: HotspotState] = [:]
    @Published var showingObservationFeedback: Bool = false
    @Published var isComplete: Bool = false
    @Published var scenarioResult: ScenarioResult? = nil
    #if targetEnvironment(simulator)
    @Published var simulatorTime: Double = 0
    #endif

    
    // MARK: - Private
    private var player: AVPlayer?
    private var videoContent: VideoScenarioContent?
    private var scenario: Scenario?
    private var timeObserver: Any?
    private var endObserver: Any?
    private var triggeredGroupIds: Set<UUID> = []
    private var expiredGroupIds: Set<UUID> = []
    private var sphereEntity: Entity?
    
    #if targetEnvironment(simulator)
    private var simulatorSphereModel: ModelEntity?
    private var simulatorColourTimer: Timer?
    private var simulatorColourIndex: Int = 0
    private let simulatorColours: [UIColor] = [
        .init(red: 0.1, green: 0.15, blue: 0.3, alpha: 1.0),
        .init(red: 0.2, green: 0.1,  blue: 0.3, alpha: 1.0),
        .init(red: 0.1, green: 0.25, blue: 0.2, alpha: 1.0),
        .init(red: 0.25, green: 0.15, blue: 0.1, alpha: 1.0),
        .init(red: 0.1, green: 0.2,  blue: 0.25, alpha: 1.0),
        .init(red: 0.2, green: 0.2,  blue: 0.1, alpha: 1.0),
    ]
    #endif
    
    // MARK: - Convenience
    
    var visitedHotspotIds: Set<UUID> {
        Set(hotspotStates.values.filter { $0.isVisited }.map { $0.id })
    }
    
    // MARK: - Setup
    
    func setup(with content: VideoScenarioContent, scenario: Scenario) {
        self.videoContent = content
        self.scenario = scenario
        for group in content.hotspotGroups {
            for hotspot in group.hotspots {
                hotspotStates[hotspot.id] = HotspotState(hotspot: hotspot)
            }
        }
    }
    
    func startPlayback() {
        startTimeObserver()
        startEndObserver()
        #if targetEnvironment(simulator)
        startSimulatorColourCycle()
        #endif
    }
    
    // MARK: - Simulator Colour Cycle
    
    #if targetEnvironment(simulator)
    private func startSimulatorColourCycle() {
        Task { [weak self] in
            while true {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                guard let self = self else { break }
                self.cycleSimulatorColour()
            }
        }
    }

    private func cycleSimulatorColour() {
        simulatorColourIndex = (simulatorColourIndex + 1) % simulatorColours.count
        let colour = simulatorColours[simulatorColourIndex]
        var material = SimpleMaterial()
        material.color = .init(tint: colour)
        simulatorSphereModel?.model?.materials = [material]
    }

    #endif
    
    // MARK: - Sphere with Video Texture
    
    func makeSphere(videoName: String) async -> Entity? {
        let videoEntity = Entity()
        
        #if targetEnvironment(simulator)
        print("⚠️ Simulator detected - using placeholder sphere (VideoMaterial requires real hardware)")
        let model = ModelEntity(
            mesh: .generateSphere(radius: 10.0),
            materials: [SimpleMaterial(color: .init(red: 0.1, green: 0.15, blue: 0.3, alpha: 1.0), isMetallic: false)]
        )
        model.scale = SIMD3<Float>(-1, 1, 1)
        videoEntity.addChild(model)
        simulatorSphereModel = model
        print("🎨 simulatorSphereModel set: \(simulatorSphereModel != nil)")

        if let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") {
            self.player = AVPlayer(playerItem: AVPlayerItem(asset: AVURLAsset(url: url)))
        }
        sphereEntity = videoEntity
        return videoEntity
        
        #else
        
        if let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") {
            let asset = AVURLAsset(url: url)
            let playerItem = AVPlayerItem(asset: asset)
            let avPlayer = AVPlayer(playerItem: playerItem)
            self.player = avPlayer
            do {
                let videoMaterial = try await VideoMaterial(avPlayer: avPlayer)
                let model = ModelEntity(mesh: .generateSphere(radius: 10.0), materials: [videoMaterial])
                model.scale = SIMD3<Float>(-1, 1, 1)
                videoEntity.addChild(model)
                sphereEntity = videoEntity
                return videoEntity
            } catch {
                print("❌ VideoMaterial failed: \(error)")
            }
        }
        
        let model = ModelEntity(
            mesh: .generateSphere(radius: 10.0),
            materials: [SimpleMaterial(color: .init(red: 0.05, green: 0.05, blue: 0.1, alpha: 1.0), isMetallic: false)]
        )
        model.scale = SIMD3<Float>(-1, 1, 1)
        videoEntity.addChild(model)
        sphereEntity = videoEntity
        return videoEntity
        
        #endif
    }
    
    // MARK: - Time Observer
    
    private func startTimeObserver() {
        guard let player = player else {
            print("startTimeObserver called but player is nil")
            return
        }
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            Task { @MainActor in
                self.checkForHotspotTriggers(at: time.seconds)
                self.checkForExpiredGroups(at: time.seconds)
            }
        }
        player.play()
    }
    
    private func startEndObserver() {
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.handleVideoEnded()
            }
        }
    }
    
    // MARK: - Trigger Logic
    
    private func checkForHotspotTriggers(at currentTime: TimeInterval) {
        guard let content = videoContent, activeGroupId == nil else { return }

        for group in content.hotspotGroups {
            guard !triggeredGroupIds.contains(group.id) else { continue }
            switch group.trigger {
            case .staticPoint(let triggerTime):
                if currentTime >= triggerTime {
                    triggeredGroupIds.insert(group.id)
                    triggerGroup(group)
                    break
                }
            case .timedWindow(let start, _):
                if currentTime >= start {
                    triggeredGroupIds.insert(group.id)
                    activeGroupId = group.id
                }
            }
        }
        #if targetEnvironment(simulator)
        simulatorTime = currentTime
        #endif
    }
    
    private func checkForExpiredGroups(at currentTime: TimeInterval) {
        guard let content = videoContent else { return }
        for group in content.hotspotGroups {
            guard case .timedWindow(_, let end) = group.trigger,
                  triggeredGroupIds.contains(group.id),
                  !expiredGroupIds.contains(group.id),
                  currentTime > end else { continue }
            expiredGroupIds.insert(group.id)
            for hotspot in group.hotspots where hotspot.role == .observation {
                if hotspotStates[hotspot.id]?.result == .notAttempted {
                    hotspotStates[hotspot.id]?.result = .missed
                }
            }
            if activeGroupId == group.id {
                activeGroupId = nil
            }
        }
    }
    
    private func triggerGroup(_ group: HotspotGroup) {
        switch group.interaction {
        case .informational, .correctIncorrect, .multipleChoice:
            player?.pause()
            activeGroupId = group.id
        case .timedObservation:
            activeGroupId = group.id
        }
    }
    
    // MARK: - Hotspot Interaction
    
    func handleHotspotTapped(_ hotspot: Hotspot, in group: HotspotGroup) {
        guard !showingPanel else { return }
        guard hotspotStates[hotspot.id]?.result == .notAttempted else { return }
        
        switch hotspot.role {
        case .informational:
            hotspotStates[hotspot.id]?.result = .passed
        case .correct:
            hotspotStates[hotspot.id]?.result = .passed
            for other in group.hotspots where other.id != hotspot.id {
                if hotspotStates[other.id]?.result == .notAttempted {
                    hotspotStates[other.id]?.result = .failed
                }
            }
        case .incorrect:
            hotspotStates[hotspot.id]?.result = .failed
        case .observation:
            hotspotStates[hotspot.id]?.result = .passed
            if hotspot.visibility == .hidden {
                showObservationFeedback()
                resumeAfterGroup(group)
                return
            }
        }
        
        selectedHotspot = hotspot
        showingPanel = true
    }
    
    func dismissPanel() {
        showingPanel = false
        selectedHotspot = nil
        
        guard let content = videoContent,
              let activeId = activeGroupId,
              let group = content.hotspotGroups.first(where: { $0.id == activeId }) else { return }
        
        let shouldResume: Bool
        switch group.interaction {
        case .informational, .timedObservation:
            shouldResume = true
        case .correctIncorrect:
            shouldResume = group.hotspots.contains {
                let result = hotspotStates[$0.id]?.result
                return result == .passed || result == .failed
            }
        case .multipleChoice:
            shouldResume = group.hotspots.contains { hotspotStates[$0.id]?.result == .passed }
        }
        
        if shouldResume {
            resumeAfterGroup(group)
        }
    }
    
    private func resumeAfterGroup(_ group: HotspotGroup) {
        activeGroupId = nil
        if case .staticPoint = group.trigger {
            player?.play()
            #if targetEnvironment(simulator)
            startSimulatorColourCycle()
            #endif
        }
    }
    
    // MARK: - Hidden Hotspot Feedback
    
    private func showObservationFeedback() {
        showingObservationFeedback = true
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            showingObservationFeedback = false
        }
    }
    
    // MARK: - Completion
    
    private nonisolated func handleVideoEnded() async {
        await MainActor.run {
            guard let content = videoContent else { return }
            simulatorColourTimer?.invalidate()
            for group in content.hotspotGroups {
                for hotspot in group.hotspots where hotspot.role == .observation {
                    if hotspotStates[hotspot.id]?.result == .notAttempted {
                        hotspotStates[hotspot.id]?.result = .missed
                    }
                }
            }
            buildResult()
            isComplete = true
        }
    }
    
    private func buildResult() {
        guard let scenario = scenario else { return }
        scenarioResult = ScenarioResult(
            scenario: scenario,
            hotspotStates: Array(hotspotStates.values)
        )
    }
    
    // MARK: - Cleanup
    
    func cleanup() {
        if let observer = timeObserver { player?.removeTimeObserver(observer) }
        if let observer = endObserver { NotificationCenter.default.removeObserver(observer) }
        #if targetEnvironment(simulator)
        simulatorColourTimer = nil
        simulatorSphereModel = nil
        #endif
        player?.pause()
        player = nil
        timeObserver = nil
        endObserver = nil
        videoContent = nil
        scenario = nil
        triggeredGroupIds = []
        expiredGroupIds = []
        hotspotStates = [:]
        activeGroupId = nil
        showingPanel = false
        selectedHotspot = nil
        isComplete = false
        scenarioResult = nil
        showingObservationFeedback = false
    }
}
