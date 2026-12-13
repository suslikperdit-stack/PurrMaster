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
    private var windowFrame = SKShapeNode()
    private var windowPane = SKShapeNode()
    private var foodMound = SKShapeNode()
    private var laserDot = SKShapeNode()
    private var decorLayer = SKNode()
    
    private let sound = CatSoundEngine()
    private let hapticSoft = UIImpactFeedbackGenerator(style: .soft)
    private let hapticMed = UIImpactFeedbackGenerator(style: .medium)
    
    private var petTime: Float = 0.0
    private var decayTimer: Timer?
    private var pawPhase: CGFloat = 0.0
    private var headVelocity: CGPoint = .zero
    private var headOffset: CGPoint = .zero
    private var headTilt: CGFloat = 0.0
    private var basePawY: CGFloat = -90
    private var isHungryState = false
    private var isKneading = false
    
    private var floorY: CGFloat { max(365, scene.size.height * 0.49) }
    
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
            sound.setPurrIntensity(isHungryState ? 0 : (petTime / 2.5))
        }
        
        let stiffness: CGFloat = 0.22
        let damping: CGFloat = 0.72
        headVelocity.x = (headVelocity.x - headOffset.x * stiffness) * damping
        headVelocity.y = (headVelocity.y - headOffset.y * stiffness) * damping
        headOffset.x = max(-5.5, min(5.5, headOffset.x + headVelocity.x))
        headOffset.y = max(-4.5, min(4.5, headOffset.y + headVelocity.y))
        headTilt *= 0.85
        
        if let n = nodes {
            n.head.position = CGPoint(x: n.baseHeadPos.x + headOffset.x, y: n.baseHeadPos.y + headOffset.y)
            n.head.zRotation = headTilt
            
            if isKneading && !isHungryState {
                pawPhase += 0.14
                let leftLift = max(0, sin(pawPhase)) * 10
                let rightLift = max(0, sin(pawPhase + .pi)) * 10
                n.leftPaw.position.y = basePawY + leftLift
                n.rightPaw.position.y = basePawY + rightLift
                n.leftPaw.yScale = leftLift < 2 ? 0.82 : 1.05
                n.rightPaw.yScale = rightLift < 2 ? 0.82 : 1.05
                n.body.zRotation = sin(pawPhase) * 0.035
            }
        }
    }
    private func setupEnvironment() {
        wallNode = SKShapeNode(rectOf: CGSize(width: 2500, height: 2500))
        wallNode.strokeColor = .clear
        wallNode.zPosition = -15
        scene.addChild(wallNode)
        
        floorNode = SKShapeNode(rectOf: CGSize(width: 2500, height: 700))
        floorNode.strokeColor = .clear
        floorNode.position = CGPoint(x: 200, y: 70)
        floorNode.zPosition = -10
        scene.addChild(floorNode)
        
        let baseboard = SKShapeNode(rectOf: CGSize(width: 2500, height: 14))
        baseboard.fillColor = UIColor.white.withAlphaComponent(0.55)
        baseboard.strokeColor = .clear
        baseboard.position = CGPoint(x: 200, y: 420)
        baseboard.zPosition = -9
        scene.addChild(baseboard)
        
        decorLayer.zPosition = -7
        scene.addChild(decorLayer)
        
        windowFrame = SKShapeNode(rectOf: CGSize(width: 155, height: 175), cornerRadius: 12)
        windowFrame.fillColor = UIColor.white.withAlphaComponent(0.9)
        windowFrame.strokeColor = UIColor.brown.withAlphaComponent(0.45)
        windowFrame.lineWidth = 4
        windowFrame.position = CGPoint(x: 200, y: 560)
        windowFrame.zPosition = -8
        scene.addChild(windowFrame)
        
        windowPane = SKShapeNode(rectOf: CGSize(width: 138, height: 158), cornerRadius: 8)
        windowPane.strokeColor = .clear
        windowFrame.addChild(windowPane)
        
        rugNode = SKShapeNode(ellipseOf: CGSize(width: 310, height: 74))
        rugNode.strokeColor = UIColor.white.withAlphaComponent(0.45)
        rugNode.lineWidth = 3
        rugNode.position = CGPoint(x: 200, y: 315)
        rugNode.zPosition = -5
        scene.addChild(rugNode)
        
        let bowl = SKShapeNode(ellipseOf: CGSize(width: 72, height: 28))
        bowl.fillColor = UIColor.systemRed
        bowl.strokeColor = UIColor.black.withAlphaComponent(0.25)
        bowl.lineWidth = 2
        bowl.position = CGPoint(x: 325, y: 310)
        bowl.zPosition = -3
        scene.addChild(bowl)
        
        foodMound = SKShapeNode(ellipseOf: CGSize(width: 56, height: 20))
        foodMound.fillColor = UIColor(red: 0.52, green: 0.30, blue: 0.14, alpha: 1.0)
        foodMound.strokeColor = .clear
        foodMound.position = CGPoint(x: 0, y: 4)
        bowl.addChild(foodMound)
        
        catContainer.position = CGPoint(x: 200, y: 395)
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
        decorLayer.removeAllChildren()
        windowPane.removeAllChildren()
        
        let crossV = SKShapeNode(rectOf: CGSize(width: 5, height: 158))
        crossV.fillColor = UIColor.white.withAlphaComponent(0.9)
        crossV.strokeColor = .clear
        windowPane.addChild(crossV)
        
        let crossH = SKShapeNode(rectOf: CGSize(width: 138, height: 5))
        crossH.fillColor = UIColor.white.withAlphaComponent(0.9)
        crossH.strokeColor = .clear
        windowPane.addChild(crossH)
        
        switch theme {
        case .cozyRoom:
            windowPane.fillColor = UIColor(red: 0.72, green: 0.88, blue: 0.99, alpha: 1.0)
            for side in [-1.0, 1.0] {
                let curtain = SKShapeNode(rectOf: CGSize(width: 34, height: 195), cornerRadius: 8)
                curtain.fillColor = UIColor(red: 0.86, green: 0.44, blue: 0.36, alpha: 0.95)
                curtain.strokeColor = UIColor.brown.withAlphaComponent(0.3)
                curtain.position = CGPoint(x: 200 + CGFloat(side * 84), y: 558)
                decorLayer.addChild(curtain)
            }
            let post = SKShapeNode(rectOf: CGSize(width: 22, height: 115), cornerRadius: 4)
            post.fillColor = UIColor(red: 0.85, green: 0.74, blue: 0.56, alpha: 1)
            post.strokeColor = UIColor.brown.withAlphaComponent(0.4)
            post.position = CGPoint(x: 56, y: 490)
            decorLayer.addChild(post)
            
            let pot = SKShapeNode(rectOf: CGSize(width: 44, height: 42), cornerRadius: 6)
            pot.fillColor = UIColor(red: 0.82, green: 0.42, blue: 0.25, alpha: 1)
            pot.strokeColor = .clear
            pot.position = CGPoint(x: 342, y: 440)
            decorLayer.addChild(pot)
            
        case .sakuraGarden:
            windowPane.fillColor = UIColor(red: 1.0, green: 0.86, blue: 0.92, alpha: 1.0)
            let blossom = SKShapeNode(circleOfRadius: 56)
            blossom.fillColor = UIColor(red: 0.99, green: 0.68, blue: 0.80, alpha: 0.95)
            blossom.strokeColor = .clear
            blossom.position = CGPoint(x: 52, y: 605)
            decorLayer.addChild(blossom)
            
            let lantern = SKShapeNode(rectOf: CGSize(width: 44, height: 95), cornerRadius: 6)
            lantern.fillColor = UIColor(white: 0.65, alpha: 1)
            lantern.strokeColor = .clear
            lantern.position = CGPoint(x: 345, y: 465)
            decorLayer.addChild(lantern)
            
        case .nightCastle:
            windowPane.fillColor = UIColor(red: 0.10, green: 0.14, blue: 0.32, alpha: 1.0)
            let moon = SKShapeNode(circleOfRadius: 22)
            moon.fillColor = UIColor(red: 1.0, green: 0.95, blue: 0.72, alpha: 1)
            moon.strokeColor = .clear
            moon.position = CGPoint(x: 24, y: 32)
            windowPane.addChild(moon)
            
            for xPos in [58.0, 342.0] {
                let banner = SKShapeNode(rectOf: CGSize(width: 48, height: 135), cornerRadius: 4)
                banner.fillColor = UIColor(red: 0.58, green: 0.16, blue: 0.24, alpha: 1)
                banner.strokeColor = UIColor.systemYellow
                banner.lineWidth = 2.5
                banner.position = CGPoint(x: CGFloat(xPos), y: 555)
                decorLayer.addChild(banner)
            }
        }
    }
    func loadCat(_ breed: CatBreed, pose: CatPose) {
        petTime = 0
        headOffset = .zero
        headVelocity = .zero
        headTilt = 0
        isKneading = false
        sound.setPurrIntensity(0)
        catContainer.removeAllActions()
        catContainer.position = CGPoint(x: scene.size.width / 2, y: floorY)
        catContainer.xScale = 1.0
        
        catContainer.removeAllChildren()
        let built = Cat2DBuilder.build(breed: breed, pose: pose)
        catContainer.addChild(built.root)
        nodes = built
        basePawY = built.leftPaw.position.y
        applyHungerVisuals()
    }
    
    func setHungry(_ hungry: Bool) {
        guard isHungryState != hungry else { return }
        isHungryState = hungry
        if hungry {
            petTime = 0
            isKneading = false
            sound.setPurrIntensity(0)
        }
        applyHungerVisuals()
    }
    
    private func applyHungerVisuals() {
        if isHungryState {
            nodes?.leftEyelid.yScale = 0.55
            nodes?.leftEyelid.position = CGPoint(x: 0, y: 6)
            nodes?.rightEyelid.yScale = 0.55
            nodes?.rightEyelid.position = CGPoint(x: 0, y: 6)
        } else {
            nodes?.leftEyelid.yScale = 0.05
            nodes?.leftEyelid.position = CGPoint(x: 0, y: 11)
            nodes?.rightEyelid.yScale = 0.05
            nodes?.rightEyelid.position = CGPoint(x: 0, y: 11)
        }
    }
    
    func petCat(dx: CGFloat, dy: CGFloat) -> Bool {
        if isHungryState {
            headTilt = sin(CGFloat(CACurrentMediaTime() * 14)) * 0.08
            return false
        }
        
        petTime = min(3.0, petTime + 0.12)
        isKneading = petTime > 1.8
        let intensity = petTime / 2.5
        sound.setPurrIntensity(intensity)
        
        if intensity > 0.3 {
            hapticSoft.impactOccurred(intensity: CGFloat(min(0.8, intensity)))
        }
        
        let targetX = max(-5.0, min(5.0, dx * 0.03))
        let targetY = max(-4.0, min(4.0, -dy * 0.03))
        headVelocity.x += (targetX - headOffset.x) * 0.25
        headVelocity.y += (targetY - headOffset.y) * 0.25
        headTilt = max(-0.14, min(0.14, -dx * 0.0015))
        
        nodes?.leftEyelid.yScale = 0.88
        nodes?.leftEyelid.position = CGPoint(x: 0, y: 2)
        nodes?.rightEyelid.yScale = 0.88
        nodes?.rightEyelid.position = CGPoint(x: 0, y: 2)
        
        return petTime > 1.2
    }
    
    func moveLaser(at point: CGPoint, in size: CGSize) {
        isKneading = false
        let skX = max(35, min(size.width - 35, point.x))
        let maxFloorY = floorY - 35
        let minFloorY = floorY - 115
        let rawY = size.height - point.y
        let skY = max(minFloorY, min(maxFloorY, rawY))
        
        laserDot.isHidden = false
        laserDot.position = CGPoint(x: skX, y: skY)
        
        if skX > catContainer.position.x + 8 {
            catContainer.xScale = -1.0
        } else if skX < catContainer.position.x - 8 {
            catContainer.xScale = 1.0
        }
        
        headOffset.y = -4
        nodes?.leftEyelid.yScale = 0.05
        nodes?.rightEyelid.yScale = 0.05
        let dirSign: CGFloat = catContainer.xScale < 0 ? -1.0 : 1.0
        let pupilX = max(-4.0, min(4.0, (skX - catContainer.position.x) * 0.025 * dirSign))
        nodes?.leftPupil.position = CGPoint(x: pupilX, y: -3.5)
        nodes?.rightPupil.position = CGPoint(x: pupilX, y: -3.5)
        
        pawPhase += 0.4
        nodes?.leftPaw.position.y = basePawY + abs(sin(pawPhase)) * 12
        nodes?.rightPaw.position.y = basePawY + abs(cos(pawPhase)) * 12
    }
    
    func pounceAtLaser() {
        guard !laserDot.isHidden else { return }
        hapticMed.impactOccurred()
        
        let targetX = max(95, min(scene.size.width - 95, laserDot.position.x))
        let baseY = floorY
        let homeX = scene.size.width / 2
        
        catContainer.xScale = (targetX >= catContainer.position.x) ? -1.0 : 1.0
        
        let jump = SKAction.move(to: CGPoint(x: (catContainer.position.x + targetX) / 2, y: baseY + 38), duration: 0.16)
        jump.timingMode = .easeOut
        let land = SKAction.move(to: CGPoint(x: targetX, y: baseY), duration: 0.15)
        land.timingMode = .easeIn
        
        let faceHome = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.catContainer.xScale = (homeX >= self.catContainer.position.x) ? -1.0 : 1.0
        }
        let returnWalk = SKAction.move(to: CGPoint(x: homeX, y: baseY), duration: 0.45)
        let resetFace = SKAction.run { [weak self] in
            self?.catContainer.xScale = 1.0
            self?.stopAction()
        }
        
        catContainer.run(SKAction.sequence([jump, land, SKAction.wait(forDuration: 0.25), faceHome, returnWalk, resetFace]))
        laserDot.isHidden = true
    }
    
    func stopAction() {
        isKneading = false
        applyHungerVisuals()
        nodes?.leftPupil.position = .zero
        nodes?.rightPupil.position = .zero
        nodes?.leftPaw.position.y = basePawY
        nodes?.rightPaw.position.y = basePawY
        nodes?.leftPaw.yScale = 1.0
        nodes?.rightPaw.yScale = 1.0
        nodes?.body.zRotation = 0
    }
    
    func rotateCat(by angle: Float) {
        catContainer.xScale = angle >= 0 ? -1.0 : 1.0
    }
    
    func feedCat(hungerRatio: Float) {
        hapticMed.impactOccurred()
        updateBowl(hungerRatio: hungerRatio)
        let baseY = floorY
        let hopUp = SKAction.moveTo(y: baseY + 22, duration: 0.14)
        let hopDown = SKAction.moveTo(y: baseY, duration: 0.14)
        catContainer.run(SKAction.sequence([hopUp, hopDown]))
    }
    
    func updateBowl(hungerRatio: Float) {
        let scale = CGFloat(max(0.05, hungerRatio))
        foodMound.xScale = scale
        foodMound.yScale = scale
    }
}
