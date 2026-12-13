import SwiftUI
import SpriteKit
import UIKit

final class Cat3DController: ObservableObject {
    let scene = SKScene(size: CGSize(width: 400, height: 800))
    private var catContainer = SKNode()
    private var nodes: Cat2DNodes?
    
    private var wallNode = SKShapeNode()
    private var floorNode = SKShapeNode()
    private var rugNode = SKShapeNode()
    private var windowPane = SKShapeNode()
    private var foodMound = SKShapeNode()
    private var laserDot = SKShapeNode()
    
    private let sound = CatSoundEngine()
    private let hapticSoft = UIImpactFeedbackGenerator(style: .soft)
    private let hapticMed = UIImpactFeedbackGenerator(style: .medium)
    
    private var petTime: Float = 0.0
    private var decayTimer: Timer?
    private var pawPhase: CGFloat = 0.0
    private var headVelocity: CGPoint = .zero
    private var headOffset: CGPoint = .zero
    
    private var floorY: CGFloat { max(220, scene.size.height * 0.34) }
    
    init() {
        scene.scaleMode = .resizeFill
        setupEnvironment()
        decayTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
            self?.updatePhysicsStep()
        }
    }
    
    private func updatePhysicsStep() {
        if petTime > 0 {
            petTime = max(0, petTime - 0.025)
            sound.setPurrIntensity(petTime / 2.5)
        }
        
        // Плавная пружинная физика головы (закон Гука с затуханием)
        let stiffness: CGFloat = 0.14
        let damping: CGFloat = 0.78
        let forceX = -headOffset.x * stiffness
        let forceY = -headOffset.y * stiffness
        
        headVelocity.x = (headVelocity.x + forceX) * damping
        headVelocity.y = (headVelocity.y + forceY) * damping
        headOffset.x += headVelocity.x
        headOffset.y += headVelocity.y
        
        if let head = nodes?.head {
            let baseHeadY: CGFloat = 58
            head.position = CGPoint(x: headOffset.x, y: baseHeadY + headOffset.y)
            head.zRotation = -headOffset.x * 0.008
        }
    }
    
    private func setupEnvironment() {
        wallNode = SKShapeNode(rectOf: CGSize(width: 2500, height: 2500))
        wallNode.strokeColor = .clear
        wallNode.zPosition = -10
        scene.addChild(wallNode)
        
        floorNode = SKShapeNode(rectOf: CGSize(width: 2500, height: 800))
        floorNode.strokeColor = .clear
        floorNode.position = CGPoint(x: 200, y: 120)
        floorNode.zPosition = -8
        scene.addChild(floorNode)
        
        let windowFrame = SKShapeNode(rectOf: CGSize(width: 170, height: 210), cornerRadius: 12)
        windowFrame.fillColor = UIColor.white.withAlphaComponent(0.85)
        windowFrame.strokeColor = UIColor.brown.withAlphaComponent(0.4)
        windowFrame.lineWidth = 4
        windowFrame.position = CGPoint(x: 200, y: 540)
        windowFrame.zPosition = -7
        scene.addChild(windowFrame)
        
        windowPane = SKShapeNode(rectOf: CGSize(width: 150, height: 190), cornerRadius: 8)
        windowPane.strokeColor = .clear
        windowFrame.addChild(windowPane)
        
        let crossV = SKShapeNode(rectOf: CGSize(width: 6, height: 190))
        crossV.fillColor = UIColor.white.withAlphaComponent(0.85)
        crossV.strokeColor = .clear
        windowFrame.addChild(crossV)
        
        let crossH = SKShapeNode(rectOf: CGSize(width: 150, height: 6))
        crossH.fillColor = UIColor.white.withAlphaComponent(0.85)
        crossH.strokeColor = .clear
        windowFrame.addChild(crossH)
        
        rugNode = SKShapeNode(ellipseOf: CGSize(width: 320, height: 85))
        rugNode.strokeColor = UIColor.white.withAlphaComponent(0.4)
        rugNode.lineWidth = 3
        rugNode.position = CGPoint(x: 200, y: 210)
        rugNode.zPosition = -5
        scene.addChild(rugNode)
        
        let bowl = SKShapeNode(ellipseOf: CGSize(width: 78, height: 32))
        bowl.fillColor = UIColor.systemRed
        bowl.strokeColor = UIColor.black.withAlphaComponent(0.2)
        bowl.lineWidth = 2
        bowl.position = CGPoint(x: 315, y: 175)
        bowl.zPosition = -3
        scene.addChild(bowl)
        
        foodMound = SKShapeNode(ellipseOf: CGSize(width: 62, height: 22))
        foodMound.fillColor = UIColor(red: 0.52, green: 0.30, blue: 0.14, alpha: 1.0)
        foodMound.strokeColor = .clear
        foodMound.position = CGPoint(x: 0, y: 4)
        bowl.addChild(foodMound)
        
        catContainer.position = CGPoint(x: 200, y: 280)
        catContainer.zPosition = 0
        scene.addChild(catContainer)
        
        laserDot = SKShapeNode(circleOfRadius: 7)
        laserDot.fillColor = .red
        laserDot.strokeColor = UIColor.red.withAlphaComponent(0.45)
        laserDot.lineWidth = 5
        laserDot.zPosition = 20
        laserDot.isHidden = true
        scene.addChild(laserDot)
    }
    func setTheme(_ theme: RoomTheme) {
        wallNode.fillColor = theme.skyColor
        floorNode.fillColor = theme.floorColor
        rugNode.fillColor = theme.rugColor
        
        switch theme {
        case .cozyRoom:
            windowPane.fillColor = UIColor(red: 0.72, green: 0.88, blue: 0.99, alpha: 1.0)
        case .sakuraGarden:
            windowPane.fillColor = UIColor(red: 1.0, green: 0.86, blue: 0.92, alpha: 1.0)
        case .nightCastle:
            windowPane.fillColor = UIColor(red: 0.12, green: 0.16, blue: 0.36, alpha: 1.0)
        }
    }
    
    func loadCat(_ breed: CatBreed, pose: CatPose) {
        petTime = 0
        headOffset = .zero
        headVelocity = .zero
        sound.setPurrIntensity(0)
        catContainer.removeAllActions()
        catContainer.position = CGPoint(x: scene.size.width / 2, y: floorY)
        catContainer.xScale = 1.0
        
        catContainer.removeAllChildren()
        let built = Cat2DBuilder.build(breed: breed, pose: pose)
        catContainer.addChild(built.root)
        nodes = built
    }
    
    func petCat(dx: CGFloat, dy: CGFloat) -> Bool {
        petTime = min(3.0, petTime + 0.12)
        let intensity = petTime / 2.5
        sound.setPurrIntensity(intensity)
        
        if intensity > 0.3 {
            hapticSoft.impactOccurred(intensity: CGFloat(min(0.8, intensity)))
        }
        
        // Плавное смещение головы за рукой без рывков
        let targetX = max(-16, min(16, dx * 0.08))
        let targetY = max(-12, min(12, -dy * 0.08))
        headVelocity.x += (targetX - headOffset.x) * 0.25
        headVelocity.y += (targetY - headOffset.y) * 0.25
        
        nodes?.leftEyelid.yScale = 0.88
        nodes?.leftEyelid.position = CGPoint(x: 0, y: 2)
        nodes?.rightEyelid.yScale = 0.88
        nodes?.rightEyelid.position = CGPoint(x: 0, y: 2)
        
        return petTime > 1.2
    }
    
    func moveLaser(at point: CGPoint, in size: CGSize) {
        let skX = max(30, min(size.width - 30, point.x))
        // Лазер светит только на пол (ниже уровня кота), не поднимаясь в воздух
        let maxFloorY = floorY - 25
        let minFloorY: CGFloat = 135
        let rawY = size.height - point.y
        let skY = max(minFloorY, min(maxFloorY, rawY))
        
        laserDot.isHidden = false
        laserDot.position = CGPoint(x: skX, y: skY)
        
        // Разворот кота к лазеру
        if skX < catContainer.position.x - 18 {
            catContainer.xScale = -1.0
        } else if skX > catContainer.position.x + 18 {
            catContainer.xScale = 1.0
        }
        
        // Наклон головы вниз к точке на полу и слежение зрачками
        headOffset.y = -10
        nodes?.leftEyelid.yScale = 0.05
        nodes?.rightEyelid.yScale = 0.05
        let pupilX = max(-4.0, min(4.0, (skX - catContainer.position.x) * 0.025 * catContainer.xScale))
        nodes?.leftPupil.position = CGPoint(x: pupilX, y: -3.5)
        nodes?.rightPupil.position = CGPoint(x: pupilX, y: -3.5)
        
        // Перебирает лапками на месте
        pawPhase += 0.4
        nodes?.leftPaw.position.y = -58 + abs(sin(pawPhase)) * 12
        nodes?.rightPaw.position.y = -58 + abs(cos(pawPhase)) * 12
    }
    
    func pounceAtLaser() {
        guard !laserDot.isHidden else { return }
        hapticMed.impactOccurred()
        
        // Прыжок строго по горизонтали вдоль пола (Y остаётся привязанным к полу)
        let targetX = max(90, min(scene.size.width - 90, laserDot.position.x))
        let baseY = floorY
        let homeX = scene.size.width / 2
        
        let jump = SKAction.move(to: CGPoint(x: (catContainer.position.x + targetX) / 2, y: baseY + 42), duration: 0.16)
        jump.timingMode = .easeOut
        let land = SKAction.move(to: CGPoint(x: targetX, y: baseY), duration: 0.15)
        land.timingMode = .easeIn
        let returnWalk = SKAction.move(to: CGPoint(x: homeX, y: baseY), duration: 0.45)
        
        catContainer.run(SKAction.sequence([jump, land, SCNActionWait(0.25), returnWalk])) { [weak self] in
            self?.stopAction()
        }
        laserDot.isHidden = true
    }
    
    private func SCNActionWait(_ sec: TimeInterval) -> SKAction {
        return SKAction.wait(forDuration: sec)
    }
    
    func stopAction() {
        nodes?.leftEyelid.yScale = 0.05
        nodes?.leftEyelid.position = CGPoint(x: 0, y: 12)
        nodes?.rightEyelid.yScale = 0.05
        nodes?.rightEyelid.position = CGPoint(x: 0, y: 12)
        nodes?.leftPupil.position = .zero
        nodes?.rightPupil.position = .zero
        nodes?.leftPaw.position.y = -62
        nodes?.rightPaw.position.y = -62
    }
    
    func rotateCat(by angle: Float) {
        catContainer.xScale = angle >= 0 ? 1.0 : -1.0
    }
    
    func feedCat(hungerRatio: Float) {
        hapticMed.impactOccurred()
        updateBowl(hungerRatio: hungerRatio)
        let baseY = floorY
        let hopUp = SKAction.moveTo(y: baseY + 24, duration: 0.14)
        let hopDown = SKAction.moveTo(y: baseY, duration: 0.14)
        catContainer.run(SKAction.sequence([hopUp, hopDown]))
    }
    
    func updateBowl(hungerRatio: Float) {
        let scale = CGFloat(max(0.05, hungerRatio))
        foodMound.xScale = scale
        foodMound.yScale = scale
    }
}
