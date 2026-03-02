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

    var body: some View {
        RealityView { content, attachments in
            guard let scenario = appState.activeScenario,
                  case .video(let videoContent) = scenario.content else { return }
            
            // Build the 360 sphere with video texture
            if let sphereEntity = await viewModel.makeSphere(videoName: videoContent.videoName) {
                content.add(sphereEntity)
            }
            
            // Start the time observer now that the player exists
            viewModel.startPlayback()
            
            // Add hotspot attachments, hidden until triggered
            for group in videoContent.hotspotGroups {
                for hotspot in group.hotspots {
                    if let attachment = attachments.entity(for: hotspot.id) {
                        attachment.position = hotspot.position
                        attachment.isEnabled = false
                        content.add(attachment)
                    }
                }
            }
            
            // Info panel as a RealityKit attachment so it floats in 3D space
            if let panel = attachments.entity(for: "infoPanel") {
                panel.position = SIMD3<Float>(0, 0.3, -2.0)
                panel.isEnabled = false
                content.add(panel)
                panelEntity = panel
            }
            
        } update: { content, attachments in
            guard let scenario = appState.activeScenario,
                  case .video(let videoContent) = scenario.content else { return }
            
            // Show/hide hotspots based on active group
            for group in videoContent.hotspotGroups {
                let isActive = viewModel.activeGroupId == group.id
                for hotspot in group.hotspots {
                    if let attachment = attachments.entity(for: hotspot.id) {
                        attachment.isEnabled = isActive
                    }
                }
            }
            
            // Show/hide info panel
            if viewModel.showingPanel, let panel = panelEntity {
                panel.position = SIMD3<Float>(0, 1.5, -1.0)
                panel.isEnabled = true
            } else {
                panelEntity?.isEnabled = false
            }
            
        } attachments: {
            if let scenario = appState.activeScenario,
               case .video(let videoContent) = scenario.content {
                
                // Hotspot beacons
                ForEach(videoContent.hotspotGroups) { group in
                    ForEach(group.hotspots) { hotspot in
                        Attachment(id: hotspot.id) {
                            HotspotBeacon(
                                hotspot: hotspot,
                                isVisited: viewModel.visitedHotspotIds.contains(hotspot.id)
                            ) {
                                viewModel.handleHotspotTapped(hotspot, in: group)
                            }
                        }
                    }
                }
                
                // Info panel attachment
                Attachment(id: "infoPanel") {
                    if let hotspot = viewModel.selectedHotspot {
                        HotspotInfoPanel(hotspot: hotspot) {
                            viewModel.dismissPanel()
                        }
                    }
                }
            }
        }
        .onAppear {
            guard let scenario = appState.activeScenario,
                  case .video(let videoContent) = scenario.content else { return }
            viewModel.setup(with: videoContent)
        }
        .onDisappear {
            viewModel.cleanup()
        }
        // Exit button
        .overlay(alignment: .topLeading) {
            Button {
                Task { await exitScenario() }
            } label: {
                Label("Exit Training", systemImage: "xmark.circle.fill")
            }
            .padding(32)
        }
    }
    
    private func exitScenario() async {
        viewModel.cleanup()
        appState.activeScenario = nil
        appState.isImmersiveSpaceOpen = false
        await dismissImmersiveSpace()
        openWindow(id: "MainMenu")
    }
}
