//
//  HotspotInfoPanel.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//


import SwiftUI

struct HotspotInfoPanel: View {
    let hotspot: Hotspot
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(panelColor.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: hotspot.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(panelColor)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    if hotspot.type != .informational {
                        Text(typeLabel)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(panelColor)
                            .textCase(.uppercase)
                            .tracking(1)
                    }
                    Text(hotspot.title)
                        .font(.title3)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            
            Divider()
            
            // Body
            Text(hotspot.body)
                .font(.body)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            
            // Continue button
            HStack {
                Spacer()
                Button("Continue", action: onDismiss)
                    .buttonStyle(.borderedProminent)
                    .tint(panelColor)
            }
        }
        .padding(24)
        .frame(width: 480)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    private var panelColor: Color {
        switch hotspot.type {
        case .correct:          return .green
        case .incorrect:        return .red
        case .informational:    return .blue
        }
    }
    
    private var typeLabel: String {
        switch hotspot.type {
        case .correct:      return "Correct"
        case .incorrect:    return "Incorrect"
        case .informational: return ""
        }
    }
}
