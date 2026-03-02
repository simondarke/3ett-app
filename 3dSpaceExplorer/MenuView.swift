//
//  MenuView.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI

struct MenuView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.openImmersiveSpace) var openImmersiveSpace
    @Environment(\.dismissWindow) var dismissWindow
    
    let scenarios = Scenario.sampleScenarios
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.red)
                    Text("Ambulance Training")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Select a training scenario to begin")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 32)
                
                // Scenario list
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(scenarios) { scenario in
                            ScenarioCard(scenario: scenario) {
                                Task {
                                    await launchScenario(scenario)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
            }
            .padding(.bottom, 32)
        }
        .frame(width: 600, height: 500)
    }
    
    private func launchScenario(_ scenario: Scenario) async {
        // Guard against opening if already open
        guard !appState.isImmersiveSpaceOpen else { return }
        
        appState.activeScenario = scenario
        
        let spaceId: String
        switch scenario.content {
        case .photo:
            spaceId = "PhotoSpace"
        case .video:
            spaceId = "VideoSpace"
        }
        
        let result = await openImmersiveSpace(id: spaceId)
        
        switch result {
        case .opened:
            appState.isImmersiveSpaceOpen = true
            dismissWindow()
        case .error, .userCancelled:
            appState.activeScenario = nil
        default:
            break
        }
    }
}

// MARK: - Scenario Card

struct ScenarioCard: View {
    let scenario: Scenario
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(iconBackground)
                        .frame(width: 64, height: 64)
                    Image(systemName: scenarioIcon)
                        .font(.system(size: 28))
                        .foregroundStyle(.white)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(scenario.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(scenario.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
    
    private var scenarioIcon: String {
        switch scenario.content {
        case .photo: return "photo.circle.fill"
        case .video: return "play.circle.fill"
        }
    }
    
    private var iconBackground: Color {
        switch scenario.content {
        case .photo: return .blue
        case .video: return .red
        }
    }
}
