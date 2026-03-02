//
//  _dSpaceExplorerApp.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//

import SwiftUI

@main
struct _dSpaceExplorerApp: App {
      @StateObject private var appState = AppState()
      
      var body: some Scene {
          
          // Main menu window
          WindowGroup {
              MenuView()
                  .environmentObject(appState)
          }
          .windowStyle(.plain)
          
          // Static photo immersive space
          ImmersiveSpace(id: "PhotoSpace") {
              PhotoImmersiveView()
                  .environmentObject(appState)
          }
          .immersionStyle(selection: .constant(.full), in: .full)
          
          // Video immersive space
          ImmersiveSpace(id: "VideoSpace") {
              VideoImmersiveView()
                  .environmentObject(appState)
          }
          .immersionStyle(selection: .constant(.full), in: .full)
      }
}
