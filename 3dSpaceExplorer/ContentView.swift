//
//  ContentView.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI
import RealityKit

struct ContentView: View {

    var body: some View {
        VStack {
            ToggleImmersiveSpaceButton()
        }
    }
}

#Preview(windowStyle: .automatic) {
    ContentView()
        .environment(AppModel())
}
