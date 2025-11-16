//
//  GardenView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI
import SceneKit

struct GardenView: View {
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                Text("Garden")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.appDeepGreen)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.appCream)

                // 3D Scene
                GardenSceneView()
            }
        }
    }
}

#if os(iOS)
struct GardenSceneView: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = createScene()
        scnView.allowsCameraControl = true
        scnView.autoenablesDefaultLighting = true
        scnView.backgroundColor = UIColor(Color.appLightYellow)
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    private func createScene() -> SCNScene {
        let scene = SCNScene()

        // Create a ground plane
        let ground = SCNFloor()
        ground.reflectivity = 0
        let groundMaterial = SCNMaterial()
        groundMaterial.diffuse.contents = UIColor(Color.appSoftGreen)
        ground.materials = [groundMaterial]

        let groundNode = SCNNode(geometry: ground)
        groundNode.position = SCNVector3(0, 0, 0)
        scene.rootNode.addChildNode(groundNode)

        // Add a sample cube as placeholder
        let box = SCNBox(width: 1, height: 1, length: 1, chamferRadius: 0)
        let boxMaterial = SCNMaterial()
        boxMaterial.diffuse.contents = UIColor(Color.appMediumGreen)
        box.materials = [boxMaterial]

        let boxNode = SCNNode(geometry: box)
        boxNode.position = SCNVector3(0, 0.5, 0)
        scene.rootNode.addChildNode(boxNode)

        // Add camera
        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(x: 0, y: 5, z: 10)
        cameraNode.eulerAngles = SCNVector3(x: -.pi / 6, y: 0, z: 0)
        scene.rootNode.addChildNode(cameraNode)

        // Add light
        let light = SCNLight()
        light.type = .directional
        light.color = UIColor.white
        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(x: 5, y: 10, z: 5)
        lightNode.eulerAngles = SCNVector3(x: -.pi / 4, y: .pi / 4, z: 0)
        scene.rootNode.addChildNode(lightNode)

        return scene
    }
}
#endif

#Preview {
    GardenView()
}
