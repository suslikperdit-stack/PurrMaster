import SwiftUI
import SceneKit
import UIKit

final class Cat3DController: ObservableObject {
    let scene = SCNScene()
    private var catRoot = SCNNode()
    private var nodes: CatNodes?
    private var floorNode = SCNNode()
    private var laserDot = SCNNode()
    
    private let sound = CatSoundEngine()
    private let hapticSoft = UIImpactFeedbackGenerator(style: .soft)
    private let hapticMed = UIImpactFeedbackGenerator(style: .medium)
    
    init() {
        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.position = SCNVector3(0, 1.4, 3.7)
        cam.eulerAngles = SCNVector3(-0.2, 0, 0)
        scene.rootNode.addChildNode(cam)
        
        let light = SCNLight()
        light.type = .directional
        light.intensity = 1000
        light.castsShadow = true
        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(2, 5, 4)
        lightNode.look(at: SCNVector3(0, 0.5, 0))
        scene.rootNode.addChildNode(lightNode)
        
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 450
        let ambNode = SCNNode()
        ambNode.light = ambient
        scene.rootNode.addChildNode(ambNode)
        
        let floorGeo = SCNCylinder(radius: 4.5, height: 0.2)
        floorNode = SCNNode(geometry: floorGeo)
        floorNode.position = SCNVector3(0, -0.1, 0)
        scene.rootNode.addChildNode(floorNode)
        
        let bowlGeo = SCNTube(innerRadius: 0.22, outerRadius: 0.28, height: 0.14)
        bowlGeo.firstMaterial?.diffuse.contents = UIColor.systemRed
        let bowl = SCNNode(geometry: bowlGeo)
        bowl.position = SCNVector3(0.75, 0.07, 0.75)
        scene.rootNode.addChildNode(bowl)
        
        let laserGeo = SCNSphere(radius: 0.06)
        laserGeo.firstMaterial?.diffuse.contents = UIColor.red
        laserGeo.firstMaterial?.emission.contents = UIColor.red
        laserDot = SCNNode(geometry: laserGeo)
        laserDot.isHidden = true
        scene.rootNode.addChildNode(laserDot)
        
        scene.rootNode.addChildNode(catRoot)
    }
    
    func setTheme(_ theme: RoomTheme) {
        scene.background.contents = theme.skyColor
        floorNode.geometry?.firstMaterial?.diffuse.contents = theme.floorColor
    }
    
    func loadCat(_ breed: CatBreed) {
        nodes = Cat3DBuilder.build(breed: breed, into: catRoot)
    }
    
    func petCat(dx: CGFloat, dy: CGFloat) {
        sound.startPurr()
        hapticSoft.impactOccurred(intensity: 0.65)
        let tx = Float(max(-0.35, min(0.35, dy * 0.01)))
        let ty = Float(max(-0.45, min(0.45, dx * 0.01)))
        nodes?.head.runAction(SCNAction.rotateTo(x: CGFloat(tx), y: CGFloat(ty), z: 0, duration: 0.15))
        nodes?.leftEye.scale = SCNVector3(1.1, 0.25, 1.0)
        nodes?.rightEye.scale = SCNVector3(1.1, 0.25, 1.0)
    }
    
    func moveLaser(dx: CGFloat, dy: CGFloat) {
        laserDot.isHidden = false
        let x = Float(max(-1.6, min(1.6, dx * 0.012)))
        let z = Float(max(0.5, min(2.2, 1.3 + dy * 0.012)))
        laserDot.position = SCNVector3(x, 0.02, z)
        nodes?.head.eulerAngles = SCNVector3(0.35, x * 0.6, 0)
        nodes?.leftEye.scale = SCNVector3(1.2, 1.2, 1.0)
        nodes?.rightEye.scale = SCNVector3(1.2, 1.2, 1.0)
    }
    
    func pounceAtLaser() {
        guard !laserDot.isHidden else { return }
        hapticMed.impactOccurred()
        let up = SCNAction.moveBy(x: 0, y: 0.3, z: 0.15, duration: 0.16)
        let down = SCNAction.moveBy(x: 0, y: -0.3, z: -0.15, duration: 0.16)
        catRoot.runAction(SCNAction.sequence([up, down]))
        laserDot.isHidden = true
        stopAction()
    }
    
    func stopAction() {
        sound.stopPurr()
        nodes?.head.runAction(SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0.3))
        nodes?.leftEye.scale = SCNVector3(1.0, 1.0, 1.0)
        nodes?.rightEye.scale = SCNVector3(1.0, 1.0, 1.0)
    }
    
    func rotateCat(by angle: Float) {
        catRoot.eulerAngles.y += angle
    }
    
    func feedCat() {
        hapticMed.impactOccurred()
        let fishGeo = SCNCapsule(capRadius: 0.05, height: 0.22)
        fishGeo.firstMaterial?.diffuse.contents = UIColor.systemTeal
        let fish = SCNNode(geometry: fishGeo)
        fish.position = SCNVector3(0, 1.8, 1.5)
        fish.eulerAngles = SCNVector3(0, 0, 1.57)
        scene.rootNode.addChildNode(fish)
        
        let drop = SCNAction.move(to: SCNVector3(0.75, 0.16, 0.75), duration: 0.45)
        let fade = SCNAction.fadeOut(withDuration: 0.3)
        fish.runAction(SCNAction.sequence([drop, SCNAction.wait(duration: 0.4), fade, SCNAction.removeFromParentNode()]))
        
        let up = SCNAction.moveBy(x: 0, y: 0.22, z: 0, duration: 0.18)
        let down = SCNAction.moveBy(x: 0, y: -0.22, z: 0, duration: 0.18)
        catRoot.runAction(SCNAction.sequence([up, down]))
    }
}
