import SwiftUI
import RealityKit

struct PhotoImmersiveView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismissImmersiveSpace) var dismissImmersiveSpace
    @Environment(\.openWindow) var openWindow
    
    @State private var hotspotStates: [HotspotState] = []
    @State private var selectedHotspot: Hotspot? = nil
    @State private var showingPanel: Bool = false
    @State private var rootEntity = Entity()
    @State private var panelEntity: Entity? = nil
    
    var body: some View {
        RealityView { content, attachments in
            content.add(rootEntity)
            
            guard let scenario = appState.activeScenario,
                  case .photo(let photoContent) = scenario.content else { return }
            
            let texture = try? await TextureResource(contentsOf: Bundle.main.url(forResource: photoContent.imageName, withExtension: "jpg")!)
            let sphere = makeSphere(texture: texture)
            rootEntity.addChild(sphere)
            
            for hotspot in photoContent.hotspots {
                if let attachment = attachments.entity(for: hotspot.id) {
                    attachment.position = hotspot.position
                    rootEntity.addChild(attachment)
                }
            }
            
            if let panel = attachments.entity(for: "infoPanel") {
                panel.position = SIMD3<Float>(0, 0.5, -2.0)
                panel.isEnabled = false
                rootEntity.addChild(panel)
                panelEntity = panel
            }
            
        } update: { content, attachments in
            panelEntity?.isEnabled = showingPanel
            
            for state in hotspotStates {
                if let attachment = attachments.entity(for: state.id) {
                    attachment.position = state.hotspot.position
                }
            }
        } attachments: {
            // Hotspot beacons
            if let scenario = appState.activeScenario,
               case .photo(let photoContent) = scenario.content {
                ForEach(hotspotStates) { state in
                    Attachment(id: state.hotspot.id) {
                        HotspotBeacon(
                            hotspot: state.hotspot,
                            isVisited: state.isVisited
                        ) {
                            handleHotspotTapped(state.hotspot)
                        }
                    }
                }
            }
            
            // Info panel as attachment so it renders in immersive space
            Attachment(id: "infoPanel") {
                if let hotspot = selectedHotspot {
                    HotspotInfoPanel(hotspot: hotspot) {
                        dismissPanel()
                    }
                }
            }
        }
        .onAppear {
            setupHotspotStates()
        }
        // Exit button still as overlay - this one does work
        .overlay(alignment: .topLeading) {
            Button {
                Task { await exitScenario() }
            } label: {
                Label("Exit Training", systemImage: "xmark.circle.fill")
            }
            .padding(32)
        }
    }
    
    // MARK: - Sphere
    
    private func makeSphere(texture: TextureResource?) -> Entity {
        let container = Entity()
        let mesh = MeshResource.generateSphere(radius: 10.0)
        
        var material = UnlitMaterial()
        if let texture = texture {
            material.color = .init(tint: .white, texture: .init(texture))
        } else {
            material.color = .init(tint: .init(white: 0.15, alpha: 1.0))
        }
        
        let model = ModelEntity(mesh: mesh, materials: [material])
        model.scale = SIMD3<Float>(-1, 1, 1)
        container.addChild(model)
        
        return container
    }
    
    // MARK: - State
    
    private func setupHotspotStates() {
        guard let scenario = appState.activeScenario,
              case .photo(let photoContent) = scenario.content else { return }
        hotspotStates = photoContent.hotspots.map { HotspotState(hotspot: $0) }
    }
    
    private func handleHotspotTapped(_ hotspot: Hotspot) {
        guard !showingPanel else { return }
        selectedHotspot = hotspot
        showingPanel = true
        if let index = hotspotStates.firstIndex(where: { $0.id == hotspot.id }) {
            hotspotStates[index].isVisited = true
        }
    }
    
    private func dismissPanel() {
        showingPanel = false
        selectedHotspot = nil
    }
    
    private func exitScenario() async {
        appState.activeScenario = nil
        appState.isImmersiveSpaceOpen = false
        await dismissImmersiveSpace()
        openWindow(id: "MainMenu")
    }
}
