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
    
    init() {
        scene.scaleMode = .resizeFill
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
        // Стена и пол
        wallNode = SKShapeNode(rectOf: CGSize(width: 2000, height: 2000))
        wallNode.strokeColor = .clear
        wallNode.zPosition = -10
        scene.addChild(wallNode)
        
        floorNode = SKShapeNode(rectOf: CGSize(width: 2000, height: 700))
        floorNode.strokeColor = .clear
        floorNode.position = CGPoint(x: 200, y: 120)
        floorNode.zPosition = -8
        scene.addChild(floorNode)
        
        // Окно с рамой на фоне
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
        
        // Уютный коврик под котом
        rugNode = SKShapeNode(ellipseOf: CGSize(width: 310, height: 85))
        rugNode.strokeColor = UIColor.white.withAlphaComponent(0.4)
        rugNode.lineWidth = 3
        rugNode.position = CGPoint(x: 200, y: 240)
        rugNode.zPosition = -5
        scene.addChild(rugNode)
        
        // Миска и корм справа внизу
        let bowl = SKShapeNode(ellipseOf: CGSize(width: 78, height: 32))
        bowl.fillColor = UIColor.systemRed
        bowl.strokeColor = UIColor.black.withAlphaComponent(0.2)
        bowl.lineWidth = 2
        bowl.position = CGPoint(x: 315, y: 190)
        bowl.zPosition = -3
        scene.addChild(bowl)
        
        foodMound = SKShapeNode(ellipseOf: CGSize(width: 62, height: 22))
        foodMound.fillColor = UIColor(red: 0.52, green: 0.30, blue: 0.14, alpha: 1.0)
        foodMound.strokeColor = .clear
        foodMound.position = CGPoint(x: 0, y: 4)
        bowl.addChild(foodMound)
        
        // Контейнер для кота
        catContainer.position = CGPoint(x: 200, y: 340)
        catContainer.zPosition = 0
        scene.addChild(catContainer)
        
        // Точка лазерной указки со свечением
        laserDot = SKShapeNode(circleOfRadius: 8)
        laserDot.fillColor = .red
        laserDot.strokeColor = UIColor.red.withAlphaComponent(0.45)
        laserDot.lineWidth = 6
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
        sound.setPurrIntensity(0)
        catContainer.removeAllActions()
        catContainer.position = CGPoint(x: scene.size.width / 2, y: scene.size.height * 0.43)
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
        
        let tilt = max(-0.18, min(0.18, -dx * 0.002))
        nodes?.head.run(SKAction.rotate(toAngle: tilt, duration: 0.15))
        
        // Прищуривание от удовольствия
        nodes?.leftEyelid.yScale = 0.88
        nodes?.leftEyelid.position = CGPoint(x: 0, y: 2)
        nodes?.rightEyelid.yScale = 0.88
        nodes?.rightEyelid.position = CGPoint(x: 0, y: 2)
        
        return petTime > 1.2
    }
    
    func moveLaser(at point: CGPoint, in size: CGSize) {
        let skPoint = CGPoint(x: point.x, y: size.height - point.y)
        laserDot.isHidden = false
        laserDot.position = skPoint
        
        // Кот поворачивается в сторону лазера
        if skPoint.x < catContainer.position.x - 15 {
            catContainer.xScale = -1.0
        } else if skPoint.x > catContainer.position.x + 15 {
            catContainer.xScale = 1.0
        }
        
        // Глаза широко открыты и следят за точкой
        nodes?.leftEyelid.yScale = 0.05
        nodes?.rightEyelid.yScale = 0.05
        let offsetX = max(-4.0, min(4.0, (skPoint.x - catContainer.position.x) * 0.02 * catContainer.xScale))
        let offsetY = max(-4.0, min(4.0, (skPoint.y - catContainer.position.y) * 0.02))
        nodes?.leftPupil.position = CGPoint(x: offsetX, y: offsetY)
        nodes?.rightPupil.position = CGPoint(x: offsetX, y: offsetY)
        
        // Мило перебирает передними лапками
        pawPhase += 0.45
        nodes?.leftPaw.position.y = -55 + abs(sin(pawPhase)) * 18
        nodes?.rightPaw.position.y = -55 + abs(cos(pawPhase)) * 18
        
        if Int(pawPhase * 2) % 4 == 0 {
            hapticSoft.impactOccurred(intensity: 0.35)
        }
    }
    
    func pounceAtLaser() {
        guard !laserDot.isHidden else { return }
        hapticMed.impactOccurred()
        
        let targetX = max(80, min(scene.size.width - 80, laserDot.position.x))
        let targetY = max(180, min(scene.size.height * 0.55, laserDot.position.y + 40))
        let homePos = CGPoint(x: scene.size.width / 2, y: scene.size.height * 0.43)
        
        let jump = SKAction.move(to: CGPoint(x: targetX, y: targetY + 45), duration: 0.18)
        jump.timingMode = .easeOut
        let land = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: 0.15)
        land.timingMode = .easeIn
        let goHome = SKAction.move(to: homePos, duration: 0.4)
        
        catContainer.run(SKAction.sequence([jump, land, SKAction.wait(duration: 0.25), goHome])) { [weak self] in
            self?.stopAction()
        }
        laserDot.isHidden = true
    }
    
    func stopAction() {
        nodes?.head.run(SKAction.rotate(toAngle: 0, duration: 0.25))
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
        let hopUp = SKAction.moveBy(x: 0, y: 35, duration: 0.15)
        let hopDown = SKAction.moveBy(x: 0, y: -35, duration: 0.15)
        catContainer.run(SKAction.sequence([hopUp, hopDown]))
    }
    
    func updateBowl(hungerRatio: Float) {
        let scale = CGFloat(max(0.05, hungerRatio))
        foodMound.xScale = scale
        foodMound.yScale = scale
    }
}


