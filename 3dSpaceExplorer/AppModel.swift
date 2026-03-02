//
//  AppModel.swift
//  3dSpaceExplorer
//
//  Created by Simon Darke on 28/02/2026.
//
import SwiftUI
import Combine

@MainActor
class AppState: ObservableObject {
    @Published var activeScenario: Scenario? = nil
    @Published var isImmersiveSpaceOpen: Bool = false
}
