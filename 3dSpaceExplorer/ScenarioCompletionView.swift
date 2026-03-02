//
//  ScenarioCompletionView.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 02/03/2026.
//
import SwiftUI

struct ScenarioCompletionView: View {
    let result: ScenarioResult
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            
            // MARK: - Header
            VStack(spacing: 16) {
                Image(systemName: headerIcon)
                    .font(.system(size: 56))
                    .foregroundStyle(headerColour)
                
                Text("Scenario Complete")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text(result.scenario.title)
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 40)
            .padding(.bottom, 32)
            
            // MARK: - Score
            HStack(spacing: 32) {
                ScoreCell(value: "\(result.scorePercentage)%", label: "Score", colour: headerColour)
                ScoreCell(value: "\(result.passed)", label: "Correct", colour: .green)
                ScoreCell(value: "\(result.failed)", label: "Incorrect", colour: .red)
                if result.missed > 0 {
                    ScoreCell(value: "\(result.missed)", label: "Missed", colour: .gray)
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
            
            Divider()
            
            // MARK: - Hotspot Breakdown
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(result.scorableHotspots) { state in
                        HotspotResultRow(state: state)
                    }
                }
                .padding(24)
            }
            
            Divider()
            
            // MARK: - Actions
            HStack(spacing: 16) {
                Button("Exit Training", action: onDismiss)
                    .buttonStyle(.bordered)
            }
            .padding(24)
        }
        .frame(width: 600)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
    }
    
    private var headerIcon: String {
        result.scorePercentage >= 80 ? "trophy.fill" : result.scorePercentage >= 50 ? "checkmark.seal.fill" : "exclamationmark.triangle.fill"
    }
    
    private var headerColour: Color {
        result.scorePercentage >= 80 ? .yellow : result.scorePercentage >= 50 ? .blue : .red
    }
}

// MARK: - Score Cell

private struct ScoreCell: View {
    let value: String
    let label: String
    let colour: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(colour)
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(colour.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Hotspot Result Row

private struct HotspotResultRow: View {
    let state: HotspotState
    
    var body: some View {
        HStack(spacing: 16) {
            // Result indicator
            ZStack {
                Circle()
                    .fill(resultColour.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: resultIcon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(resultColour)
            }
            
            // Hotspot info
            VStack(alignment: .leading, spacing: 4) {
                Text(state.hotspot.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(resultLabel)
                    .font(.caption)
                    .foregroundStyle(resultColour)
            }
            
            Spacer()
            
            // Role badge
            if state.hotspot.role != .informational {
                Text(roleBadge)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .textCase(.uppercase)
                    .tracking(0.8)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.secondary.opacity(0.12), in: Capsule())
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var resultColour: Color {
        switch state.result {
        case .notAttempted: return .gray
        case .passed:       return .green
        case .failed:       return .red
        case .missed:       return .orange
        }
    }
    
    private var resultIcon: String {
        switch state.result {
        case .notAttempted: return "minus.circle"
        case .passed:       return "checkmark.circle.fill"
        case .failed:       return "xmark.circle.fill"
        case .missed:       return "clock.badge.xmark.fill"
        }
    }
    
    private var resultLabel: String {
        switch state.result {
        case .notAttempted: return "Not attempted"
        case .passed:       return "Correct"
        case .failed:       return "Incorrect"
        case .missed:       return "Missed — window expired"
        }
    }
    
    private var roleBadge: String {
        switch state.hotspot.role {
        case .informational: return ""
        case .correct, .incorrect: return "Decision"
        case .observation:   return "Observation"
        }
    }
}
