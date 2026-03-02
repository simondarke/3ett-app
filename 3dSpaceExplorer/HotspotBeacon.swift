//
//  HotspotBeacon.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI

struct HotspotBeacon: View {
    let hotspot: Hotspot
    let result: HotspotResult
    let onTap: () -> Void
    
    @State private var isPulsing = false

    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Pulse ring — only shown when not yet attempted
                if result == .notAttempted {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 3)
                        .frame(width: isPulsing ? 400 : 300, height: isPulsing ? 400 : 300)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isPulsing)
                }

                // Border ring
                Circle()
                    .stroke(borderColour, lineWidth: 4)
                    .frame(width: 400, height: 400)

                // Main fill
                Circle()
                    .fill(fillColour)
                    .frame(width: 380, height: 300)

                // Icon
                Image(systemName: iconName)
                    .font(.system(size: 60, weight: .semibold))
                    .foregroundStyle(iconColour)
            }
            .scaleEffect(result == .notAttempted ? 1.0 : 0.85)
            .animation(.easeInOut(duration: 0.3), value: result == .notAttempted)
        }
        .buttonStyle(.plain)
        .contentShape(Circle().scale(1.5))
        .disabled(result != .notAttempted) // Prevent re-tapping after answered
        .onAppear {
            isPulsing = true
        }
    }
    
    private var borderColour: Color {
        switch result {
        case .notAttempted:  return .blue
        case .passed:        return .green
        case .failed:        return .red
        case .missed:        return .gray.opacity(0.4)
        }
    }
    
    private var fillColour: Color {
        switch result {
        case .notAttempted:  return .white
        case .passed:        return .green.opacity(0.8)
        case .failed:        return .red.opacity(0.8)
        case .missed:        return .gray.opacity(0.4)
        }
    }
    
    private var iconName: String {
        switch result {
        case .notAttempted:  return hotspot.icon
        case .passed:        return "checkmark"
        case .failed:        return "xmark"
        case .missed:        return "clock.badge.xmark"
        }
    }
    
    private var iconColour: Color {
        switch result {
        case .notAttempted:  return .blue
        case .passed:        return .white
        case .failed:        return .white
        case .missed:        return .white.opacity(0.6)
        }
    }
}
