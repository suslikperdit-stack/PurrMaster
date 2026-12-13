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
    private var basePawY: CGFloat = -90
    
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
            sound.setPurrIntensity(petTime / 2.5)
        }
        
        let stiffness: CGFloat = 0.14
        let damping: CGFloat = 0.78
        headVelocity.x = (headVelocity.x - headOffset.x * stiffness) * damping
        headVelocity.y = (headVelocity.y - headOffset.y * stiffness) * damping
        headOffset.x += headVelocity.x
        headOffset.y += headVelocity.y
        
        if let n = nodes {
            n.head.position = CGPoint(x: n.baseHeadPos.x + headOffset.x, y: n.baseHeadPos.y + headOffset.y)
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
        
        // Перекладины окна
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
            // Шторы по бокам окна
            for side in [-1.0, 1.0] {
                let curtain = SKShapeNode(rectOf: CGSize(width: 34, height: 195), cornerRadius: 8)
                curtain.fillColor = UIColor(red: 0.86, green: 0.44, blue: 0.36, alpha: 0.95)
                curtain.strokeColor = UIColor.brown.withAlphaComponent(0.3)
                curtain.position = CGPoint(x: 200 + CGFloat(side * 84), y: 558)
                decorLayer.addChild(curtain)
            }
            // Когтеточка с джутовым столбиком и помпоном слева
            let scratchBase = SKShapeNode(rectOf: CGSize(width: 68, height: 14), cornerRadius: 5)
            scratchBase.fillColor = UIColor(red: 0.78, green: 0.62, blue: 0.48, alpha: 1)
            scratchBase.strokeColor = .clear
            scratchBase.position = CGPoint(x: 56, y: 428)
            decorLayer.addChild(scratchBase)
            
            let post = SKShapeNode(rectOf: CGSize(width: 22, height: 115), cornerRadius: 4)
            post.fillColor = UIColor(red: 0.85, green: 0.74, blue: 0.56, alpha: 1)
            post.strokeColor = UIColor.brown.withAlphaComponent(0.4)
            post.position = CGPoint(x: 56, y: 490)
            decorLayer.addChild(post)
            
            let topPerch = SKShapeNode(rectOf: CGSize(width: 58, height: 12), cornerRadius: 5)
            topPerch.fillColor = UIColor(red: 0.78, green: 0.62, blue: 0.48, alpha: 1)
            topPerch.strokeColor = .clear
            topPerch.position = CGPoint(x: 56, y: 550)
            decorLayer.addChild(topPerch)
            
            // Горшок с монстерой справа
            let pot = SKShapeNode(rectOf: CGSize(width: 44, height: 42), cornerRadius: 6)
            pot.fillColor = UIColor(red: 0.82, green: 0.42, blue: 0.25, alpha: 1)
            pot.strokeColor = .clear
            pot.position = CGPoint(x: 342, y: 440)
            decorLayer.addChild(pot)
            
            for angle in [-0.45, 0.0, 0.45] {
                let leaf = SKShapeNode(ellipseOf: CGSize(width: 22, height: 44))
                leaf.fillColor = UIColor(red: 0.22, green: 0.62, blue: 0.30, alpha: 1)
                leaf.strokeColor = .clear
                leaf.position = CGPoint(x: CGFloat(angle * 28), y: 34)
                leaf.zRotation = CGFloat(-angle)
                pot.addChild(leaf)
            }
            
        case .sakuraGarden:
            windowPane.fillColor = UIColor(red: 1.0, green: 0.86, blue: 0.92, alpha: 1.0)
            // Ствол сакуры и розовые кроны слева
            let trunk = SKShapeNode(rectOf: CGSize(width: 28, height: 220), cornerRadius: 8)
            trunk.fillColor = UIColor(red: 0.36, green: 0.24, blue: 0.20, alpha: 1)
            trunk.strokeColor = .clear
            trunk.position = CGPoint(x: 45, y: 525)
            decorLayer.addChild(trunk)
            
            for (dx, dy, rad) in [(45.0, 620.0, 58.0), (85.0, 595.0, 46.0), (20.0, 585.0, 44.0)] {
                let blossom = SKShapeNode(circleOfRadius: CGFloat(rad))
                blossom.fillColor = UIColor(red: 0.99, green: 0.68, blue: 0.80, alpha: 0.95)
                blossom.strokeColor = .clear
                blossom.position = CGPoint(x: CGFloat(dx), y: CGFloat(dy))
                decorLayer.addChild(blossom)
            }
            
            // Каменный японский фонарь справа
            let lanternBase = SKShapeNode(rectOf: CGSize(width: 44, height: 95), cornerRadius: 6)
            lanternBase.fillColor = UIColor(white: 0.65, alpha: 1)
            lanternBase.strokeColor = .clear
            lanternBase.position = CGPoint(x: 345, y: 465)
            decorLayer.addChild(lanternBase)
            
            let lanternGlow = SKShapeNode(rectOf: CGSize(width: 24, height: 24), cornerRadius: 4)
            lanternGlow.fillColor = UIColor.systemYellow
            lanternGlow.strokeColor = .clear
            lanternGlow.position = CGPoint(x: 0, y: 24)
            lanternBase.addChild(lanternGlow)
            
        case .nightCastle:
            windowPane.fillColor = UIColor(red: 0.10, green: 0.14, blue: 0.32, alpha: 1.0)
            let moon = SKShapeNode(circleOfRadius: 22)
            moon.fillColor = UIColor(red: 1.0, green: 0.95, blue: 0.72, alpha: 1)
            moon.strokeColor = .clear
            moon.position = CGPoint(x: 24, y: 32)
            windowPane.addChild(moon)
            
            // Королевские знамёна и факелы по бокам
            for xPos in [58.0, 342.0] {
                let banner = SKShapeNode(rectOf: CGSize(width: 48, height: 135), cornerRadius: 4)
                banner.fillColor = UIColor(red: 0.58, green: 0.16, blue: 0.24, alpha: 1)
                banner.strokeColor = UIColor.systemYellow
                banner.lineWidth = 2.5
                banner.position = CGPoint(x: CGFloat(xPos), y: 555)
                decorLayer.addChild(banner)
                
                let torch = SKShapeNode(rectOf: CGSize(width: 10, height: 36), cornerRadius: 3)
                torch.fillColor = UIColor.brown
                torch.strokeColor = .clear
                torch.position = CGPoint(x: CGFloat(xPos), y: 455)
                decorLayer.addChild(torch)
                
                let flame = SKShapeNode(ellipseOf: CGSize(width: 18, height: 28))
                flame.fillColor = UIColor.orange
                flame.strokeColor = .clear
                flame.position = CGPoint(x: 0, y: 24)
                torch.addChild(flame)
            }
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
        basePawY = built.leftPaw.position.y
    }
    
    func petCat(dx: CGFloat, dy: CGFloat) -> Bool {
        petTime = min(3.0, petTime + 0.12)
        let intensity = petTime / 2.5
        sound.setPurrIntensity(intensity)
        
        if intensity > 0.3 {
            hapticSoft.impactOccurred(intensity: CGFloat(min(0.8, intensity)))
        }
        
        let targetX = max(-14, min(14, dx * 0.08))
        let targetY = max(-10, min(10, -dy * 0.08))
        headVelocity.x += (targetX - headOffset.x) * 0.25
        headVelocity.y += (targetY - headOffset.y) * 0.25
        
        nodes?.leftEyelid.yScale = 0.88
        nodes?.leftEyelid.position = CGPoint(x: 0, y: 2)
        nodes?.rightEyelid.yScale = 0.88
        nodes?.rightEyelid.position = CGPoint(x: 0, y: 2)
        
        return petTime > 1.2
    }
    
    func moveLaser(at point: CGPoint, in size: CGSize) {
        let skX = max(35, min(size.width - 35, point.x))
        let maxFloorY = floorY - 35
        let minFloorY = floorY - 115
        let rawY = size.height - point.y
        let skY = max(minFloorY, min(maxFloorY, rawY))
        
        laserDot.isHidden = false
        laserDot.position = CGPoint(x: skX, y: skY)
        
        if skX < catContainer.position.x - 18 {
            catContainer.xScale = -1.0
        } else if skX > catContainer.position.x + 18 {
            catContainer.xScale = 1.0
        }
        
        headOffset.y = -8
        nodes?.leftEyelid.yScale = 0.05
        nodes?.rightEyelid.yScale = 0.05
        let pupilX = max(-4.0, min(4.0, (skX - catContainer.position.x) * 0.025 * catContainer.xScale))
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
        
        let jump = SKAction.move(to: CGPoint(x: (catContainer.position.x + targetX) / 2, y: baseY + 38), duration: 0.16)
        jump.timingMode = .easeOut
        let land = SKAction.move(to: CGPoint(x: targetX, y: baseY), duration: 0.15)
        land.timingMode = .easeIn
        let returnWalk = SKAction.move(to: CGPoint(x: homeX, y: baseY), duration: 0.45)
        
       catContainer.run(SKAction.sequence([jump, land, SKAction.wait(forDuration: 0.25), returnWalk])) { [weak self] in

            self?.stopAction()
        }
        laserDot.isHidden = true
    }
    
    func stopAction() {
        nodes?.leftEyelid.yScale = 0.05
        nodes?.leftEyelid.position = CGPoint(x: 0, y: 11)
        nodes?.rightEyelid.yScale = 0.05
        nodes?.rightEyelid.position = CGPoint(x: 0, y: 11)
        nodes?.leftPupil.position = .zero
        nodes?.rightPupil.position = .zero
        nodes?.leftPaw.position.y = basePawY
        nodes?.rightPaw.position.y = basePawY
    }
    
    func rotateCat(by angle: Float) {
        catContainer.xScale = angle >= 0 ? 1.0 : -1.0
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

