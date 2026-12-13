import SwiftUI
import SpriteKit
import UIKit

struct CatBreed: Identifiable {
    let id = UUID()
    let name: String
    let title: String
    let storyText: String
    let bodyColor: UIColor
    let earColor: UIColor
    let innerEarColor: UIColor
    let eyeColor: UIColor
    let stripeColor: UIColor?
    let isFluffy: Bool
    let requiredLove: Int
}

let catChapters: [CatBreed] = [
    CatBreed(
        name: "Рыжик",
        title: "Глава 1: Подъездный скиталец",
        storyText: "Ты нашёл его под дождём. Он дрожит и не доверяет людям. Погладь его аккуратно, чтобы он согрелся.",
        bodyColor: UIColor(red: 0.95, green: 0.55, blue: 0.20, alpha: 1.0),
        earColor: UIColor(red: 0.85, green: 0.40, blue: 0.15, alpha: 1.0),
        innerEarColor: UIColor(red: 0.98, green: 0.72, blue: 0.75, alpha: 1.0),
        eyeColor: UIColor(red: 0.25, green: 0.75, blue: 0.30, alpha: 1.0),
        stripeColor: UIColor(red: 0.80, green: 0.35, blue: 0.10, alpha: 1.0),
        isFluffy: false,
        requiredLove: 100
    ),
    CatBreed(
        name: "Барсик (Британец)",
        title: "Глава 2: Плюшевый аристократ",
        storyText: "Рыжик привёл друга. Этот плюшевый британский кот любит, когда ему чешут щёчки и за ушами.",
        bodyColor: UIColor(red: 0.45, green: 0.50, blue: 0.58, alpha: 1.0),
        earColor: UIColor(red: 0.35, green: 0.40, blue: 0.48, alpha: 1.0),
        innerEarColor: UIColor(red: 0.75, green: 0.60, blue: 0.65, alpha: 1.0),
        eyeColor: UIColor(red: 0.95, green: 0.65, blue: 0.10, alpha: 1.0),
        stripeColor: nil,
        isFluffy: true,
        requiredLove: 250
    ),
    CatBreed(
        name: "Луна (Сиамская)",
        title: "Глава 3: Капризная принцесса",
        storyText: "Грациозная сиамская кошка требует особого подхода. Гладь плавно, чтобы завоевать её сердце.",
        bodyColor: UIColor(red: 0.93, green: 0.88, blue: 0.80, alpha: 1.0),
        earColor: UIColor(red: 0.25, green: 0.18, blue: 0.15, alpha: 1.0),
        innerEarColor: UIColor(red: 0.85, green: 0.65, blue: 0.65, alpha: 1.0),
        eyeColor: UIColor(red: 0.15, green: 0.65, blue: 0.95, alpha: 1.0),
        stripeColor: nil,
        isFluffy: false,
        requiredLove: 450
    ),
    CatBreed(
        name: "Зевс (Мейн-кун)",
        title: "Глава 4: Хранитель Кошачьего Замка",
        storyText: "Огромный лесной гигант с кисточками на ушах. Подружись с ним, чтобы открыть свой приют-замок!",
        bodyColor: UIColor(red: 0.30, green: 0.24, blue: 0.20, alpha: 1.0),
        earColor: UIColor(red: 0.18, green: 0.14, blue: 0.12, alpha: 1.0),
        innerEarColor: UIColor(red: 0.80, green: 0.60, blue: 0.60, alpha: 1.0),
        eyeColor: UIColor(red: 0.90, green: 0.75, blue: 0.20, alpha: 1.0),
        stripeColor: UIColor(red: 0.15, green: 0.12, blue: 0.10, alpha: 1.0),
        isFluffy: true,
        requiredLove: 700
    )
]

class CatPhysicsScene: SKScene {
    var onPetProgress: ((Int) -> Void)?
    
    private var catHead: SKShapeNode!
    private var catBody: SKShapeNode!
    private var leftEye: SKShapeNode!
    private var rightEye: SKShapeNode!
    private var tail: SKShapeNode!
    
    private let hapticSoft = UIImpactFeedbackGenerator(style: .soft)
    private var lastTouchLocation: CGPoint?
    
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.98, green: 0.95, blue: 0.90, alpha: 1.0)
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        hapticSoft.prepare()
    }
    
    func loadCat(breed: CatBreed) {
        removeAllChildren()
        physicsWorld.removeAllJoints()
        
        let center = CGPoint(x: size.width / 2, y: size.height / 2 - 30)
        
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 210, height: 45))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.08)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: center.x, y: center.y - 125)
        addChild(shadow)
        
        let anchor = SKNode()
        anchor.position = center
        anchor.physicsBody = SKPhysicsBody(circleOfRadius: 5)
        anchor.physicsBody?.isDynamic = false
        addChild(anchor)
        
        tail = SKShapeNode(rectOf: CGSize(width: breed.isFluffy ? 34 : 22, height: 105), cornerRadius: 15)
        tail.fillColor = breed.earColor
        tail.strokeColor = .clear
        tail.position = CGPoint(x: center.x + 85, y: center.y - 70)
        tail.zRotation = -0.55
        addChild(tail)
        
        let bodyWidth: CGFloat = breed.isFluffy ? 190 : 165
        catBody = SKShapeNode(ellipseOf: CGSize(width: bodyWidth, height: 145))
        catBody.fillColor = breed.bodyColor
        catBody.strokeColor = .clear
        catBody.position = CGPoint(x: center.x, y: center.y - 60)
        catBody.physicsBody = SKPhysicsBody(circleOfRadius: 72)
        catBody.physicsBody?.allowsRotation = false
        catBody.physicsBody?.linearDamping = 8.0
        addChild(catBody)
        
        let chest = SKShapeNode(ellipseOf: CGSize(width: 85, height: 75))
        chest.fillColor = UIColor.white.withAlphaComponent(0.25)
        chest.strokeColor = .clear
        chest.position = CGPoint(x: 0, y: 15)
        catBody.addChild(chest)
        
        for side in [-1.0, 1.0] {
            let paw = SKShapeNode(ellipseOf: CGSize(width: 42, height: 28))
            paw.fillColor = breed.bodyColor
            paw.strokeColor = breed.earColor.withAlphaComponent(0.3)
            paw.lineWidth = 2
            paw.position = CGPoint(x: CGFloat(side * 42), y: -62)
            catBody.addChild(paw)
        }
        
        let bodySpring = SKPhysicsJointSpring.joint(
            withBodyA: anchor.physicsBody!,
            bodyB: catBody.physicsBody!,
            anchorA: CGPoint(x: center.x, y: center.y - 60),
            anchorB: catBody.position
        )
        bodySpring.frequency = 4.0
        bodySpring.damping = 0.7
        physicsWorld.add(bodySpring)
        
        let headRadius: CGFloat = breed.isFluffy ? 82 : 74
        catHead = SKShapeNode(circleOfRadius: headRadius)
        catHead.fillColor = breed.bodyColor
        catHead.strokeColor = .clear
        catHead.position = CGPoint(x: center.x, y: center.y + 45)
        catHead.physicsBody = SKPhysicsBody(circleOfRadius: headRadius)
        catHead.physicsBody?.linearDamping = 6.0
        catHead.physicsBody?.angularDamping = 6.0
        addChild(catHead)
        
        if breed.isFluffy {
            for side in [-1.0, 1.0] {
                let cheekFluff = SKShapeNode(circleOfRadius: 34)
                cheekFluff.fillColor = breed.bodyColor
                cheekFluff.strokeColor = .clear
                cheekFluff.position = CGPoint(x: CGFloat(side * 58), y: -15)
                catHead.addChild(cheekFluff)
            }
        }
        
        if breed.name.contains("Сиамская") {
            let mask = SKShapeNode(ellipseOf: CGSize(width: 90, height: 68))
            mask.fillColor = breed.earColor.withAlphaComponent(0.85)
            mask.strokeColor = .clear
            mask.position = CGPoint(x: 0, y: -12)
            catHead.addChild(mask)
        }
        
        let headSpring = SKPhysicsJointSpring.joint(
            withBodyA: catBody.physicsBody!,
            bodyB: catHead.physicsBody!,
            anchorA: catBody.position,
            anchorB: catHead.position
        )
        headSpring.frequency = 5.5
        headSpring.damping = 0.6
        physicsWorld.add(headSpring)
        
        let leftEar = createEar(outerColor: breed.earColor, innerColor: breed.innerEarColor, hasTufts: breed.name.contains("Мейн-кун"))
        leftEar.position = CGPoint(x: -46, y: 62)
        leftEar.zRotation = 0.35
        catHead.addChild(leftEar)
        
        let rightEar = createEar(outerColor: breed.earColor, innerColor: breed.innerEarColor, hasTufts: breed.name.contains("Мейн-кун"))
        rightEar.position = CGPoint(x: 46, y: 62)
        rightEar.zRotation = -0.35
        catHead.addChild(rightEar)
        
        if let stripeCol = breed.stripeColor {
            for i in -1...1 {
                let stripe = SKShapeNode(rectOf: CGSize(width: 7, height: 22), cornerRadius: 3.5)
                stripe.fillColor = stripeCol
                stripe.strokeColor = .clear
                stripe.position = CGPoint(x: CGFloat(i * 15), y: 54)
                catHead.addChild(stripe)
            }
        }
        
        leftEye = createEye(color: breed.eyeColor)
        leftEye.position = CGPoint(x: -28, y: 10)
        catHead.addChild(leftEye)
        
        rightEye = createEye(color: breed.eyeColor)
        rightEye.position = CGPoint(x: 28, y: 10)
        catHead.addChild(rightEye)
        
        for side in [-1.0, 1.0] {
            let muzzle = SKShapeNode(circleOfRadius: 15)
            muzzle.fillColor = UIColor.white.withAlphaComponent(breed.name.contains("Сиамская") ? 0.15 : 0.45)
            muzzle.strokeColor = .clear
            muzzle.position = CGPoint(x: CGFloat(side * 13), y: -18)
            catHead.addChild(muzzle)
        }
        
        let nose = SKShapeNode(circleOfRadius: 6.5)
        nose.fillColor = UIColor(red: 0.95, green: 0.55, blue: 0.60, alpha: 1.0)
        nose.strokeColor = .clear
        nose.position = CGPoint(x: 0, y: -9)
        catHead.addChild(nose)
        
        addWhiskers(to: catHead)
    }
    private func createEar(outerColor: UIColor, innerColor: UIColor, hasTufts: Bool) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -24, y: -15))
        path.addLine(to: CGPoint(x: 0, y: 34))
        path.addLine(to: CGPoint(x: 24, y: -15))
        path.closeSubpath()
        let ear = SKShapeNode(path: path)
        ear.fillColor = outerColor
        ear.strokeColor = .clear
        
        let innerPath = CGMutablePath()
        innerPath.move(to: CGPoint(x: -13, y: -10))
        innerPath.addLine(to: CGPoint(x: 0, y: 20))
        innerPath.addLine(to: CGPoint(x: 13, y: -10))
        innerPath.closeSubpath()
        let innerEar = SKShapeNode(path: innerPath)
        innerEar.fillColor = innerColor
        innerEar.strokeColor = .clear
        ear.addChild(innerEar)
        
        if hasTufts {
            let tuft = SKShapeNode(rectOf: CGSize(width: 4, height: 14), cornerRadius: 2)
            tuft.fillColor = outerColor
            tuft.strokeColor = .clear
            tuft.position = CGPoint(x: 0, y: 38)
            ear.addChild(tuft)
        }
        
        return ear
    }
    
    private func createEye(color: UIColor) -> SKShapeNode {
        let eye = SKShapeNode(circleOfRadius: 12)
        eye.fillColor = color
        eye.strokeColor = .clear
        
        let pupil = SKShapeNode(ellipseOf: CGSize(width: 7, height: 16))
        pupil.fillColor = .black
        pupil.strokeColor = .clear
        eye.addChild(pupil)
        
        let shine = SKShapeNode(circleOfRadius: 3.5)
        shine.fillColor = .white
        shine.strokeColor = .clear
        shine.position = CGPoint(x: -3, y: 4)
        eye.addChild(shine)
        
        return eye
    }
    
    private func addWhiskers(to head: SKShapeNode) {
        for side in [-1.0, 1.0] {
            for row in [-1, 0, 1] {
                let whiskerPath = CGMutablePath()
                whiskerPath.move(to: CGPoint(x: CGFloat(side * 22), y: CGFloat(-14 + row * 6)))
                whiskerPath.addLine(to: CGPoint(x: CGFloat(side * 68), y: CGFloat(-10 + row * 10)))
                let whisker = SKShapeNode(path: whiskerPath)
                whisker.strokeColor = UIColor.white.withAlphaComponent(0.75)
                whisker.lineWidth = 2.0
                whisker.lineCap = .round
                head.addChild(whisker)
            }
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        if let lastLoc = lastTouchLocation {
            let dx = location.x - lastLoc.x
            let dy = location.y - lastLoc.y
            let distance = hypot(dx, dy)
            
            if catHead.contains(location) || catBody.contains(location) {
                let impulse = CGVector(dx: dx * 1.8, dy: dy * 1.8)
                catHead.physicsBody?.applyImpulse(impulse)
                
                leftEye.yScale = 0.22
                rightEye.yScale = 0.22
                
                tail.zRotation = -0.55 + sin(CGFloat(CACurrentMediaTime() * 12)) * 0.35
                
                if distance > 4 {
                    hapticSoft.impactOccurred(intensity: 0.65)
                    spawnHeart(at: location)
                    onPetProgress?(Int(distance / 5))
                }
            }
        }
        lastTouchLocation = location
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        lastTouchLocation = nil
        let openEyes = SKAction.scaleY(to: 1.0, duration: 0.2)
        leftEye.run(openEyes)
        rightEye.run(openEyes)
    }
    
    private func spawnHeart(at position: CGPoint) {
        let heart = SKLabelNode(text: "❤️")
        heart.fontSize = 22
        heart.position = position
        addChild(heart)
        
        let moveUp = SKAction.moveBy(x: CGFloat.random(in: -22...22), y: 75, duration: 0.8)
        let fadeOut = SKAction.fadeOut(withDuration: 0.8)
        heart.run(SKAction.sequence([SKAction.group([moveUp, fadeOut]), SKAction.removeFromParent()]))
    }
}

struct ContentView: View {
    @State private var currentChapterIndex = 0
    @State private var lovePoints = 0
    @State private var gameCompleted = false
    @State private var scene = CatPhysicsScene(size: CGSize(width: 400, height: 600))
    
    var currentBreed: CatBreed {
        catChapters[currentChapterIndex]
    }
    
    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()
                .onAppear {
                    scene.scaleMode = .resizeFill
                    scene.loadCat(breed: currentBreed)
                    scene.onPetProgress = { points in
                        addLove(points)
                    }
                }
            
            VStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(currentBreed.title)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Text(currentBreed.name)
                        .font(.title2)
                        .fontWeight(.heavy)
                    
                    Text(currentBreed.storyText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    ProgressView(value: Double(min(lovePoints, currentBreed.requiredLove)), total: Double(currentBreed.requiredLove))
                        .tint(.pink)
                        .padding(.top, 4)
                    
                    HStack {
                        Text("Доверие: \(lovePoints) / \(currentBreed.requiredLove)")
                            .font(.caption)
                            .fontWeight(.semibold)
                        Spacer()
                        if lovePoints >= currentBreed.requiredLove {
                            Button(action: nextChapter) {
                                Text(currentChapterIndex < catChapters.count - 1 ? "Следующий кот →" : "Финал!")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.orange)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                        }
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .padding()
                
                Spacer()
                
                Text("Гладь кота пальцем по экрану")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .padding(.bottom, 20)
            }
        }
        .alert("Поздравляем! 🎉", isPresented: $gameCompleted) {
            Button("Начать заново") {
                currentChapterIndex = 0
                lovePoints = 0
                scene.loadCat(breed: currentBreed)
            }
        } message: {
            Text("Все коты доверяют тебе! Ты построил лучший Кошачий Замок.")
        }
    }
    
    private func addLove(_ points: Int) {
        lovePoints += max(1, points)
    }
    
    private func nextChapter() {
        if currentChapterIndex < catChapters.count - 1 {
            currentChapterIndex += 1
            lovePoints = 0
            scene.loadCat(breed: currentBreed)
        } else {
            gameCompleted = true
        }
    }
}
