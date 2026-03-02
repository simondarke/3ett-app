//
//  VideoImmersiveView.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI
import RealityKit
import AVFoundation

struct VideoImmersiveView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismissImmersiveSpace) var dismissImmersiveSpace
    @Environment(\.openWindow) var openWindow
    
    @StateObject private var viewModel = VideoScenarioViewModel()
    @State private var panelEntity: Entity? = nil
    @State private var hudEntity: Entity? = nil

    @AttachmentContentBuilder
    private var videoAttachments: some AttachmentContent {
        if let scenario = appState.activeScenario,
           case .video(let videoContent) = scenario.content {
            
            ForEach(videoContent.hotspotGroups) { group in
                ForEach(group.hotspots.filter { $0.visibility == .visible }) { hotspot in
                    Attachment(id: hotspot.id) {
                        HotspotBeacon(
                            hotspot: hotspot,
                            result: viewModel.hotspotStates[hotspot.id]?.result ?? .notAttempted
                        ) {
                            viewModel.handleHotspotTapped(hotspot, in: group)
                        }
                    }
                }
            }
            
            ForEach(videoContent.hotspotGroups) { group in
                ForEach(group.hotspots.filter { $0.visibility == .hidden }) { hotspot in
                    Attachment(id: hotspot.id) {
                        Color.clear
                            .frame(width: 200, height: 200)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.handleHotspotTapped(hotspot, in: group)
                            }
                    }
                }
            }
            
            Attachment(id: "infoPanel") {
                if let hotspot = viewModel.selectedHotspot {
                    HotspotInfoPanel(hotspot: hotspot) {
                        viewModel.dismissPanel()
                    }
                }
            }
            
            #if targetEnvironment(simulator)
            Attachment(id: "hud") {
                Text(String(format: "⏱ %.1fs", viewModel.simulatorTime))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 8))
            }
            #endif
        }
    }
    
    var body: some View {
        RealityView { content, attachments in
            guard let scenario = appState.activeScenario,
                  case .video(let videoContent) = scenario.content else { return }
            
            viewModel.setup(with: videoContent, scenario: scenario)
            
            if let sphereEntity = await viewModel.makeSphere(videoName: videoContent.videoName) {
                content.add(sphereEntity)
            }
            
            viewModel.startPlayback()
            
            for group in videoContent.hotspotGroups {
                for hotspot in group.hotspots {
                    if let attachment = attachments.entity(for: hotspot.id) {
                        attachment.position = hotspot.position
                        attachment.isEnabled = false
                        content.add(attachment)
                    }
                }
            }
            
            if let panel = attachments.entity(for: "infoPanel") {
                panel.position = SIMD3<Float>(0, 1.5, -1.5)
                panel.isEnabled = false
                content.add(panel)
                panelEntity = panel
            }
            
            #if targetEnvironment(simulator)
            if let hud = attachments.entity(for: "hud") {
                hud.position = SIMD3<Float>(0, -0.4, -1.0)
                content.add(hud)
                hudEntity = hud
            }
            #endif
            
        } update: { content, attachments in
            guard let scenario = appState.activeScenario,
                  case .video(let videoContent) = scenario.content else { return }
            
            for group in videoContent.hotspotGroups {
                let isActive = viewModel.activeGroupId == group.id
                for hotspot in group.hotspots {
                    if let attachment = attachments.entity(for: hotspot.id) {
                        attachment.isEnabled = isActive
                    }
                }
            }
            
            if viewModel.showingPanel, let panel = panelEntity {
                panel.position = SIMD3<Float>(0, 1.5, -1.0)
                panel.isEnabled = true
            } else {
                panelEntity?.isEnabled = false
            }
            
            // Keep HUD locked in front of viewer
            #if targetEnvironment(simulator)
            hudEntity?.position = SIMD3<Float>(0, -0.4, -1.0)
            #endif
            
        } attachments: {
            videoAttachments
        }
        .onDisappear {
            viewModel.cleanup()
        }
        .overlay(alignment: .topTrailing) {
            if viewModel.showingObservationFeedback {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.green)
                    Text("Hazard identified")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                .padding(32)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .overlay(alignment: .topLeading) {
            Button {
                Task { await exitScenario() }
            } label: {
                Label("Exit Training", systemImage: "xmark.circle.fill")
            }
            .padding(32)
        }
        .sheet(isPresented: .constant(viewModel.isComplete)) {
            if let result = viewModel.scenarioResult {
                ScenarioCompletionView(result: result) {
                    Task { await exitScenario() }
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.showingObservationFeedback)
        .animation(.easeInOut(duration: 0.3), value: viewModel.showingPanel)
    }
    
    private func exitScenario() async {
        viewModel.cleanup()
        appState.activeScenario = nil
        appState.isImmersiveSpaceOpen = false
        await dismissImmersiveSpace()
        openWindow(id: "MainMenu")
    }
}
