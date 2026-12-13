import SwiftUI
import SceneKit
import UIKit

final class Cat3DController: ObservableObject {
    let scene = SCNScene()
    private var catRoot = SCNNode()
    private var nodes: CatNodes?
    private var floorNode = SCNNode()
    private var rugNode = SCNNode()
    private var laserDot = SCNNode()
    private var foodPileNode = SCNNode()
    
    private let sound = CatSoundEngine()
    private let hapticSoft = UIImpactFeedbackGenerator(style: .soft)
    private let hapticMed = UIImpactFeedbackGenerator(style: .medium)
    
    private var petTime: Float = 0.0
    private var decayTimer: Timer?
    private var pawStep: Float = 0.0
    
    init() {
        setupEnvironment()
        decayTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.petTime > 0 {
                self.petTime = max(0, self.petTime - 0.08)
                self.sound.setPurrIntensity(self.petTime / 2.5)
            }
        }
    }
    
    private func setupEnvironment() {
        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.position = SCNVector3(0, 1.55, 4.1)
        cam.eulerAngles = SCNVector3(-0.24, 0, 0)
        scene.rootNode.addChildNode(cam)
        
        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 1100
        sun.castsShadow = true
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.position = SCNVector3(2.5, 5.5, 4.0)
        sunNode.look(at: SCNVector3(0, 0.4, 0))
        scene.rootNode.addChildNode(sunNode)
        
        let amb = SCNLight()
        amb.type = .ambient
        amb.intensity = 480
        let ambNode = SCNNode()
        ambNode.light = amb
        scene.rootNode.addChildNode(ambNode)
        
        floorNode = SCNNode(geometry: SCNCylinder(radius: 6.5, height: 0.2))
        floorNode.position = SCNVector3(0, -0.1, 0)
        scene.rootNode.addChildNode(floorNode)
        
        rugNode = SCNNode(geometry: SCNCylinder(radius: 1.55, height: 0.03))
        rugNode.position = SCNVector3(0, 0.015, 0.1)
        scene.rootNode.addChildNode(rugNode)
        
        for xPos in [-2.2, 2.2] {
            let pillar = SCNNode(geometry: SCNCylinder(radius: 0.18, height: 2.6))
            pillar.geometry?.firstMaterial?.diffuse.contents = UIColor.brown.withAlphaComponent(0.7)
            pillar.position = SCNVector3(Float(xPos), 1.2, -1.9)
            scene.rootNode.addChildNode(pillar)
            
            let crown = SCNNode(geometry: SCNSphere(radius: 0.78))
            crown.geometry?.firstMaterial?.diffuse.contents = UIColor.systemGreen.withAlphaComponent(0.85)
            crown.position = SCNVector3(Float(xPos), 2.5, -1.9)
            scene.rootNode.addChildNode(crown)
        }
        
        let bowl = SCNNode(geometry: SCNTube(innerRadius: 0.24, outerRadius: 0.30, height: 0.14))
        bowl.geometry?.firstMaterial?.diffuse.contents = UIColor.systemRed
        bowl.position = SCNVector3(0.95, 0.07, 0.85)
        scene.rootNode.addChildNode(bowl)
        
        foodPileNode = SCNNode(geometry: SCNSphere(radius: 0.21))
        foodPileNode.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.55, green: 0.32, blue: 0.16, alpha: 1)
        foodPileNode.scale = SCNVector3(1.0, 0.45, 1.0)
        foodPileNode.position = SCNVector3(0.95, 0.08, 0.85)
        scene.rootNode.addChildNode(foodPileNode)
        
        laserDot = SCNNode(geometry: SCNSphere(radius: 0.06))
        laserDot.geometry?.firstMaterial?.diffuse.contents = UIColor.red
        laserDot.geometry?.firstMaterial?.emission.contents = UIColor.red
        laserDot.isHidden = true
        scene.rootNode.addChildNode(laserDot)
        
        scene.rootNode.addChildNode(catRoot)
    }

    func setTheme(_ theme: RoomTheme) {
        scene.background.contents = theme.skyColor
        floorNode.geometry?.firstMaterial?.diffuse.contents = theme.floorColor
        rugNode.geometry?.firstMaterial?.diffuse.contents = theme.rugColor
    }
    
    func loadCat(_ breed: CatBreed, pose: CatPose) {
        petTime = 0
        sound.setPurrIntensity(0)
        catRoot.position = SCNVector3(0, 0, 0)
        catRoot.eulerAngles = SCNVector3(0, 0, 0)
        nodes = Cat3DBuilder.build(breed: breed, pose: pose, into: catRoot)
    }
    
    func petCat(dx: CGFloat, dy: CGFloat) -> Bool {
        petTime = min(3.0, petTime + 0.12)
        let intensity = petTime / 2.5
        sound.setPurrIntensity(intensity)
        
        if intensity > 0.3 {
            hapticSoft.impactOccurred(intensity: CGFloat(min(0.8, intensity)))
        }
        
        let tx = Float(max(-0.3, min(0.3, dy * 0.008)))
        let ty = Float(max(-0.4, min(0.4, dx * 0.008)))
        nodes?.head.runAction(SCNAction.rotateTo(x: CGFloat(tx), y: CGFloat(ty), z: 0, duration: 0.15))
        nodes?.leftEyelid.scale = SCNVector3(1.05, 0.85, 1.05)
        nodes?.rightEyelid.scale = SCNVector3(1.05, 0.85, 1.05)
        
        return petTime > 1.2
    }
    
    func moveLaser(at point: CGPoint, in size: CGSize) {
        laserDot.isHidden = false
        let normX = Float((point.x / max(1, size.width)) - 0.5) * 4.4
        let normZ = Float((point.y / max(1, size.height)) - 0.45) * 4.2
        let x = max(-2.2, min(2.2, normX))
        let z = max(-1.5, min(2.5, normZ))
        
        laserDot.position = SCNVector3(x, 0.03, z)
        
        let angleY = atan2(x - catRoot.position.x, z - catRoot.position.z)
        catRoot.eulerAngles.y = angleY
        nodes?.head.eulerAngles = SCNVector3(0.38, 0, 0)
        nodes?.leftEyelid.scale = SCNVector3(1.05, 0.05, 1.05)
        nodes?.rightEyelid.scale = SCNVector3(1.05, 0.05, 1.05)
        
        pawStep += 0.35
        nodes?.leftPaw.eulerAngles.x = -0.55 + sin(pawStep) * 0.45
        nodes?.rightPaw.eulerAngles.x = -0.55 - sin(pawStep) * 0.45
        
        if Int(pawStep * 2) % 3 == 0 {
            hapticSoft.impactOccurred(intensity: 0.4)
        }
    }
    
    func pounceAtLaser() {
        guard !laserDot.isHidden else { return }
        hapticMed.impactOccurred()
        
        let targetX = laserDot.position.x * 0.55
        let targetZ = laserDot.position.z * 0.55
        
        let jumpUp = SCNAction.move(to: SCNVector3(targetX, 0.38, targetZ), duration: 0.18)
        jumpUp.timingMode = .easeOut
        let land = SCNAction.move(to: SCNVector3(targetX, 0.0, targetZ), duration: 0.16)
        land.timingMode = .easeIn
        let returnCenter = SCNAction.move(to: SCNVector3(0, 0, 0), duration: 0.45)
        
        nodes?.leftPaw.eulerAngles.x = -1.1
        nodes?.rightPaw.eulerAngles.x = -1.1
        
        catRoot.runAction(SCNAction.sequence([jumpUp, land, SCNAction.wait(duration: 0.25), returnCenter])) { [weak self] in
            self?.stopAction()
        }
        laserDot.isHidden = true
    }
    
    func stopAction() {
        nodes?.head.runAction(SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.3))
        nodes?.leftEyelid.scale = SCNVector3(1.05, 0.05, 1.05)
        nodes?.rightEyelid.scale = SCNVector3(1.05, 0.05, 1.05)
        nodes?.leftPaw.runAction(SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.25))
        nodes?.rightPaw.runAction(SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.25))
    }
    
    func rotateCat(by angle: Float) {
        catRoot.eulerAngles.y += angle
    }
    
    func feedCat(hungerRatio: Float) {
        hapticMed.impactOccurred()
        foodPileNode.scale = SCNVector3(1.0, max(0.05, 0.45 * hungerRatio), 1.0)
        let up = SCNAction.moveBy(x: 0, y: 0.20, z: 0, duration: 0.16)
        let down = SCNAction.moveBy(x: 0, y: -0.20, z: 0, duration: 0.16)
        catRoot.runAction(SCNAction.sequence([up, down]))
    }
    
    func updateBowl(hungerRatio: Float) {
        foodPileNode.scale = SCNVector3(1.0, max(0.02, 0.45 * hungerRatio), 1.0)
    }
}

