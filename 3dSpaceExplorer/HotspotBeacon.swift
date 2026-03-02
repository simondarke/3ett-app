//
//  HotspotBeacon.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI

struct HotspotBeacon: View {
    let hotspot: Hotspot
    let isVisited: Bool
    let onTap: () -> Void
    
    @State private var isPulsing = false

    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Pulse ring
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 3)
                    .frame(width: isPulsing ? 400 : 300, height: isPulsing ? 400 : 300)

                // Border ring
                Circle()
                    .stroke(isVisited ? Color.gray.opacity(0.5) : Color.blue, lineWidth: 4)
                    .frame(width: 400, height: 400)

                // Main fill
                Circle()
                    .fill(isVisited ? Color.gray.opacity(0.6) : Color.white)
                    .frame(width: 380, height: 300)

                // Icon
                Image(systemName: isVisited ? "checkmark" : hotspot.icon)
                    .font(.system(size: 60, weight: .semibold))
                    .foregroundStyle(isVisited ? Color.white.opacity(0.7) : Color.blue)
            }
            .scaleEffect(isVisited ? 0.85 : 1.0)
            .animation(.easeInOut(duration: 0.3), value: isVisited)
        }
        .buttonStyle(.plain)
        .contentShape(Circle().scale(1.5))
        .onAppear {
            isPulsing = true
        }
    }
}
