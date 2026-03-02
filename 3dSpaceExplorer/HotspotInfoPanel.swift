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
                        .fill(panelColour.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: hotspot.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(panelColour)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    if let label = roleLabel {
                        Text(label)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(panelColour)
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
                    .tint(panelColour)
            }
        }
        .padding(24)
        .frame(width: 480)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
    
    private var panelColour: Color {
        switch hotspot.role {
        case .informational:    return .blue
        case .correct:          return .green
        case .incorrect:        return .red
        case .observation:      return .orange
        }
    }
    
    // nil means no label shown (informational hotspots)
    private var roleLabel: String? {
        switch hotspot.role {
        case .informational:    return nil
        case .correct:          return "Correct"
        case .incorrect:        return "Incorrect"
        case .observation:      return "Hazard"
        }
    }
}
