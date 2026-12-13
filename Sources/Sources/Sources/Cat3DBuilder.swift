import SpriteKit
import UIKit

struct Cat2DNodes {
    let root: SKNode
    let body: SKNode
    let head: SKNode
    let tail: SKShapeNode
    let leftPupil: SKShapeNode
    let rightPupil: SKShapeNode
    let leftEyelid: SKShapeNode
    let rightEyelid: SKShapeNode
    let leftPaw: SKNode
    let rightPaw: SKNode
    let mouth: SKShapeNode
}

enum Cat2DBuilder {
    static func build(breed: CatBreed, pose: CatPose) -> Cat2DNodes {
        let root = SKNode()
        
        // Мягкая тень на полу
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 230, height: 48))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.14)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -115)
        root.addChild(shadow)
        
        // Хвост (плавная изогнутая дуга)
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: 40, y: -60))
        tailPath.addCurve(
            to: CGPoint(x: 135, y: 25),
            control1: CGPoint(x: 115, y: -75),
            control2: CGPoint(x: 150, y: -25)
        )
        let tail = SKShapeNode(path: tailPath)
        tail.strokeColor = breed.accent
        tail.lineWidth = breed.fluffy ? 34 : 22
        tail.lineCap = .round
        root.addChild(tail)
        
        let wagL = SKAction.rotate(toAngle: 0.14, duration: 0.9)
        let wagR = SKAction.rotate(toAngle: -0.14, duration: 0.9)
        wagL.timingMode = .easeInEaseOut
        wagR.timingMode = .easeInEaseOut
        tail.run(SKAction.repeatForever(SKAction.sequence([wagL, wagR])))
        
        // Тело
        let bodyNode = SKNode()
        bodyNode.position = CGPoint(x: 0, y: -45)
        root.addChild(bodyNode)
        
        let bodyW: CGFloat = breed.fluffy ? 195 : 168
        let bodyH: CGFloat = 155
        let torso = SKShapeNode(ellipseOf: CGSize(width: bodyW, height: bodyH))
        torso.fillColor = breed.fur
        torso.strokeColor = breed.accent.withAlphaComponent(0.35)
        torso.lineWidth = 3
        bodyNode.addChild(torso)
        
        // Грудка
        let chest = SKShapeNode(ellipseOf: CGSize(width: bodyW * 0.55, height: bodyH * 0.6))
        chest.fillColor = UIColor.white.withAlphaComponent(0.35)
        chest.strokeColor = .clear
        chest.position = CGPoint(x: 0, y: 12)
        bodyNode.addChild(chest)
        
        // Подвижные передние лапки с подушечками
        let leftPaw = makePaw(fur: breed.fur, accent: breed.accent)
        leftPaw.position = CGPoint(x: -44, y: -62)
        bodyNode.addChild(leftPaw)
        
        let rightPaw = makePaw(fur: breed.fur, accent: breed.accent)
        rightPaw.position = CGPoint(x: 44, y: -62)
        bodyNode.addChild(rightPaw)
        
        // Дыхание тела
        let breatheIn = SKAction.scaleY(to: 1.04, duration: 1.2)
        let breatheOut = SKAction.scaleY(to: 1.0, duration: 1.2)
        torso.run(SKAction.repeatForever(SKAction.sequence([breatheIn, breatheOut])))
                // Голова
        let headNode = SKNode()
        headNode.position = CGPoint(x: 0, y: 58)
        root.addChild(headNode)
        
        // Ушки с внутренней розовой раковиной
        let earScale: CGFloat = breed.bigEars ? 1.3 : 1.0
        for side in [-1.0, 1.0] {
            let ear = makeEar(outer: breed.accent, folded: breed.foldedEars, scale: earScale)
            ear.position = CGPoint(x: CGFloat(side * 52), y: 58)
            ear.zRotation = CGFloat(-side * 0.35)
            headNode.addChild(ear)
        }
        
        let headW: CGFloat = breed.fluffy ? 184 : 162
        let headH: CGFloat = breed.fluffy ? 154 : 142
        let skull = SKShapeNode(ellipseOf: CGSize(width: headW, height: headH))
        skull.fillColor = breed.fur
        skull.strokeColor = breed.accent.withAlphaComponent(0.35)
        skull.lineWidth = 3
        headNode.addChild(skull)
        
        // Полоски на лбу для полосатых пород
        if breed.name.contains("Рыжик") || breed.name.contains("полосатый") || breed.name.contains("Бенгальская") || breed.name.contains("Тойгер") {
            for i in -1...1 {
                let stripe = SKShapeNode(rectOf: CGSize(width: 7, height: 22), cornerRadius: 3.5)
                stripe.fillColor = breed.accent.withAlphaComponent(0.75)
                stripe.strokeColor = .clear
                stripe.position = CGPoint(x: CGFloat(i * 16), y: 50)
                headNode.addChild(stripe)
            }
        }
        
        // Глаза, зрачки и веки
        let leftEye = makeEye(irisColor: breed.eyes, furColor: breed.fur)
        leftEye.container.position = CGPoint(x: -34, y: 10)
        headNode.addChild(leftEye.container)
        
        let rightEye = makeEye(irisColor: breed.eyes, furColor: breed.fur)
        rightEye.container.position = CGPoint(x: 34, y: 10)
        headNode.addChild(rightEye.container)
        
        // Щёчки, носик, ротик и усы
        for side in [-1.0, 1.0] {
            let cheek = SKShapeNode(circleOfRadius: 16)
            cheek.fillColor = UIColor.white.withAlphaComponent(0.55)
            cheek.strokeColor = .clear
            cheek.position = CGPoint(x: CGFloat(side * 14), y: -22)
            headNode.addChild(cheek)
            
            for row in [-1, 0, 1] {
                let wPath = CGMutablePath()
                wPath.move(to: CGPoint(x: CGFloat(side * 24), y: CGFloat(-18 + row * 6)))
                wPath.addLine(to: CGPoint(x: CGFloat(side * 76), y: CGFloat(-12 + row * 11)))
                let whisker = SKShapeNode(path: wPath)
                whisker.strokeColor = UIColor.white.withAlphaComponent(0.85)
                whisker.lineWidth = 2.2
                whisker.lineCap = .round
                headNode.addChild(whisker)
            }
        }
        
        let nose = SKShapeNode(ellipseOf: CGSize(width: 16, height: 11))
        nose.fillColor = UIColor(red: 0.96, green: 0.52, blue: 0.58, alpha: 1.0)
        nose.strokeColor = .clear
        nose.position = CGPoint(x: 0, y: -11)
        headNode.addChild(nose)
        
        let mouthPath = CGMutablePath()
        mouthPath.move(to: CGPoint(x: -12, y: -26))
        mouthPath.addQuadCurve(to: CGPoint(x: 0, y: -21), control: CGPoint(x: -6, y: -32))
        mouthPath.addQuadCurve(to: CGPoint(x: 12, y: -26), control: CGPoint(x: 6, y: -32))
        let mouth = SKShapeNode(path: mouthPath)
        mouth.strokeColor = breed.accent
        mouth.lineWidth = 2.5
        mouth.lineCap = .round
        headNode.addChild(mouth)
        
        applyPose(pose, body: bodyNode, head: headNode, leftLid: leftEye.lid, rightLid: rightEye.lid)
        
        return Cat2DNodes(
            root: root, body: bodyNode, head: headNode, tail: tail,
            leftPupil: leftEye.pupil, rightPupil: rightEye.pupil,
            leftEyelid: leftEye.lid, rightEyelid: rightEye.lid,
            leftPaw: leftPaw, rightPaw: rightPaw, mouth: mouth
        )
    }
    
    private static func makePaw(fur: UIColor, accent: UIColor) -> SKNode {
        let node = SKNode()
        let paw = SKShapeNode(ellipseOf: CGSize(width: 44, height: 32))
        paw.fillColor = fur
        paw.strokeColor = accent.withAlphaComponent(0.4)
        paw.lineWidth = 2.5
        node.addChild(paw)
        
        for i in -1...1 {
            let toe = SKShapeNode(circleOfRadius: 4)
            toe.fillColor = UIColor(red: 0.96, green: 0.65, blue: 0.70, alpha: 0.8)
            toe.strokeColor = .clear
            toe.position = CGPoint(x: CGFloat(i * 9), y: -5)
            node.addChild(toe)
        }
        return node
    }
    
    private static func makeEar(outer: UIColor, folded: Bool, scale: CGFloat) -> SKNode {
        let node = SKNode()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -26 * scale, y: -15))
        path.addQuadCurve(to: CGPoint(x: 0, y: 42 * scale), control: CGPoint(x: -18 * scale, y: 28 * scale))
        path.addQuadCurve(to: CGPoint(x: 26 * scale, y: -15), control: CGPoint(x: 18 * scale, y: 28 * scale))
        path.closeSubpath()
        
        let ear = SKShapeNode(path: path)
        ear.fillColor = outer
        ear.strokeColor = .clear
        node.addChild(ear)
        
        let inner = SKShapeNode(ellipseOf: CGSize(width: 22 * scale, height: 30 * scale))
        inner.fillColor = UIColor(red: 0.98, green: 0.72, blue: 0.76, alpha: 1.0)
        inner.strokeColor = .clear
        inner.position = CGPoint(x: 0, y: 6 * scale)
        node.addChild(inner)
        
        if folded {
            node.yScale = 0.55
        }
        return node
    }
    
    private static func makeEye(irisColor: UIColor, furColor: UIColor) -> (container: SKNode, pupil: SKShapeNode, lid: SKShapeNode) {
        let container = SKNode()
        let white = SKShapeNode(circleOfRadius: 17)
        white.fillColor = .white
        white.strokeColor = UIColor.black.withAlphaComponent(0.15)
        white.lineWidth = 1.5
        container.addChild(white)
        
        let iris = SKShapeNode(circleOfRadius: 13)
        iris.fillColor = irisColor
        iris.strokeColor = .clear
        container.addChild(iris)
        
        let pupil = SKShapeNode(ellipseOf: CGSize(width: 9, height: 18))
        pupil.fillColor = .black
        pupil.strokeColor = .clear
        iris.addChild(pupil)
        
        let shine = SKShapeNode(circleOfRadius: 4)
        shine.fillColor = .white
        shine.strokeColor = .clear
        shine.position = CGPoint(x: -4, y: 5)
        pupil.addChild(shine)
        
        let lid = SKShapeNode(ellipseOf: CGSize(width: 36, height: 36))
        lid.fillColor = furColor
        lid.strokeColor = .clear
        lid.yScale = 0.05
        lid.position = CGPoint(x: 0, y: 12)
        container.addChild(lid)
        
        return (container, pupil, lid)
    }
    
    private static func applyPose(_ pose: CatPose, body: SKNode, head: SKNode, leftLid: SKShapeNode, rightLid: SKShapeNode) {
        switch pose {
        case .sitting:
            body.position = CGPoint(x: 0, y: -45)
            head.position = CGPoint(x: 0, y: 58)
        case .lying:
            body.position = CGPoint(x: 0, y: -68)
            body.yScale = 0.78
            body.xScale = 1.15
            head.position = CGPoint(x: 0, y: 12)
        case .sleeping:
            body.position = CGPoint(x: 0, y: -72)
            body.yScale = 0.75
            body.xScale = 1.18
            head.position = CGPoint(x: 18, y: -5)
            head.zRotation = -0.25
            leftLid.yScale = 1.0
            leftLid.position = .zero
            rightLid.yScale = 1.0
            rightLid.position = .zero
        case .stretching:
            body.position = CGPoint(x: -10, y: -55)
            body.xScale = 1.25
            body.yScale = 0.85
            head.position = CGPoint(x: 28, y: 20)
            head.zRotation = -0.15
        }
    }
}

