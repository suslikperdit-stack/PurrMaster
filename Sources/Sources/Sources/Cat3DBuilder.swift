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
    let baseHeadPos: CGPoint
}

enum Cat2DBuilder {
    static func build(breed: CatBreed, pose: CatPose) -> Cat2DNodes {
        let root = SKNode()
        root.setScale(0.82)
        
        let shadow = SKShapeNode(ellipseOf: CGSize(width: pose == .sitting ? 190 : 250, height: 36))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.16)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -96)
        root.addChild(shadow)
        
        let tail = makeTail(for: pose, breed: breed)
        root.addChild(tail)
        
        let bodyNode = SKNode()
        root.addChild(bodyNode)
        
        let torso = makeTorso(for: pose, breed: breed)
        bodyNode.addChild(torso)
        
        if pose != .sleeping {
            let collar = SKShapeNode(rectOf: CGSize(width: 86, height: 10), cornerRadius: 5)
            collar.fillColor = UIColor.systemRed
            collar.strokeColor = .clear
            collar.position = pose == .sitting ? CGPoint(x: 0, y: 12) : CGPoint(x: -32, y: -22)
            collar.zRotation = pose == .sitting ? 0 : 0.45
            bodyNode.addChild(collar)
            
            let bell = SKShapeNode(circleOfRadius: 6.5)
            bell.fillColor = UIColor.systemYellow
            bell.strokeColor = UIColor.orange
            bell.lineWidth = 1.5
            bell.position = CGPoint(x: collar.position.x, y: collar.position.y - 6)
            bodyNode.addChild(bell)
        }
        
        let leftPaw = makePaw(fur: breed.fur, accent: breed.accent)
        let rightPaw = makePaw(fur: breed.fur, accent: breed.accent)
        positionPaws(for: pose, left: leftPaw, right: rightPaw)
        bodyNode.addChild(leftPaw)
        bodyNode.addChild(rightPaw)
        
        let bIn = SKAction.scaleY(to: 1.03, duration: 1.2)
        let bOut = SKAction.scaleY(to: 1.0, duration: 1.2)
        torso.run(SKAction.repeatForever(SKAction.sequence([bIn, bOut])))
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
    let baseHeadPos: CGPoint
}

enum Cat2DBuilder {
    static func build(breed: CatBreed, pose: CatPose) -> Cat2DNodes {
        let root = SKNode()
        root.setScale(0.82)
        
        let shadow = SKShapeNode(ellipseOf: CGSize(width: pose == .sitting ? 190 : 250, height: 36))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.16)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -96)
        root.addChild(shadow)
        
        let tail = makeTail(for: pose, breed: breed)
        root.addChild(tail)
        
        let bodyNode = SKNode()
        root.addChild(bodyNode)
        
        let torso = makeTorso(for: pose, breed: breed)
        bodyNode.addChild(torso)
        
        if pose != .sleeping {
            let collar = SKShapeNode(rectOf: CGSize(width: 86, height: 10), cornerRadius: 5)
            collar.fillColor = UIColor.systemRed
            collar.strokeColor = .clear
            collar.position = pose == .sitting ? CGPoint(x: 0, y: 12) : CGPoint(x: -32, y: -22)
            collar.zRotation = pose == .sitting ? 0 : 0.45
            bodyNode.addChild(collar)
            
            let bell = SKShapeNode(circleOfRadius: 6.5)
            bell.fillColor = UIColor.systemYellow
            bell.strokeColor = UIColor.orange
            bell.lineWidth = 1.5
            bell.position = CGPoint(x: collar.position.x, y: collar.position.y - 6)
            bodyNode.addChild(bell)
        }
        
        let leftPaw = makePaw(fur: breed.fur, accent: breed.accent)
        let rightPaw = makePaw(fur: breed.fur, accent: breed.accent)
        positionPaws(for: pose, left: leftPaw, right: rightPaw)
        bodyNode.addChild(leftPaw)
        bodyNode.addChild(rightPaw)
        
        let bIn = SKAction.scaleY(to: 1.03, duration: 1.2)
        let bOut = SKAction.scaleY(to: 1.0, duration: 1.2)
                let headNode = SKNode()
        torso.run(SKAction.repeatForever(SKAction.sequence([bIn, bOut])))

        let baseHeadPos: CGPoint
        switch pose {
        case .sitting:
            baseHeadPos = CGPoint(x: 0, y: 54)
        case .lying:
            baseHeadPos = CGPoint(x: -48, y: 14)
        case .sleeping:
            baseHeadPos = CGPoint(x: -18, y: -38)
            headNode.zRotation = 0.22
        case .stretching:
            baseHeadPos = CGPoint(x: -64, y: -24)
            headNode.zRotation = 0.14
        }
        headNode.position = baseHeadPos
        root.addChild(headNode)
        
        let earScale: CGFloat = breed.bigEars ? 1.28 : 1.0
        for side in [-1.0, 1.0] {
            let ear = makeEar(outer: breed.accent, folded: breed.foldedEars, scale: earScale)
            ear.position = CGPoint(x: CGFloat(side * 45), y: 50)
            ear.zRotation = CGFloat(-side * 0.34)
            headNode.addChild(ear)
        }
        
        let headW: CGFloat = breed.fluffy ? 162 : 146
        let headH: CGFloat = breed.fluffy ? 136 : 126
        let skull = SKShapeNode(ellipseOf: CGSize(width: headW, height: headH))
        skull.fillColor = breed.fur
        skull.strokeColor = breed.accent.withAlphaComponent(0.45)
        skull.lineWidth = 3
        headNode.addChild(skull)
        
        if breed.name.contains("Сиамская") || breed.name.contains("Тайская") || breed.name.contains("маскарадная") {
            let mask = SKShapeNode(ellipseOf: CGSize(width: 92, height: 70))
            mask.fillColor = breed.accent.withAlphaComponent(0.75)
            mask.strokeColor = .clear
            mask.position = CGPoint(x: 0, y: -12)
            headNode.addChild(mask)
        } else if breed.name.contains("Рыжик") || breed.name.contains("полосатый") || breed.name.contains("Бенгальская") || breed.name.contains("Тойгер") {
            for i in -1...1 {
                let stripe = SKShapeNode(rectOf: CGSize(width: 6, height: 18), cornerRadius: 3)
                stripe.fillColor = breed.accent.withAlphaComponent(0.75)
                stripe.strokeColor = .clear
                stripe.position = CGPoint(x: CGFloat(i * 15), y: 44)
                headNode.addChild(stripe)
            }
        }
        
        let leftEye = makeEye(irisColor: breed.eyes, furColor: breed.fur, closed: pose == .sleeping)
        leftEye.container.position = CGPoint(x: -30, y: 8)
        headNode.addChild(leftEye.container)
        
        let rightEye = makeEye(irisColor: breed.eyes, furColor: breed.fur, closed: pose == .sleeping)
        rightEye.container.position = CGPoint(x: 30, y: 8)
        headNode.addChild(rightEye.container)
        
        for side in [-1.0, 1.0] {
            let cheek = SKShapeNode(circleOfRadius: 13)
            cheek.fillColor = UIColor.white.withAlphaComponent(0.5)
            cheek.strokeColor = .clear
            cheek.position = CGPoint(x: CGFloat(side * 12), y: -19)
            headNode.addChild(cheek)
            
            for row in [-1, 0, 1] {
                let wPath = CGMutablePath()
                wPath.move(to: CGPoint(x: CGFloat(side * 20), y: CGFloat(-15 + row * 5)))
                wPath.addLine(to: CGPoint(x: CGFloat(side * 66), y: CGFloat(-10 + row * 9)))
                let whisker = SKShapeNode(path: wPath)
                whisker.strokeColor = UIColor.white.withAlphaComponent(0.85)
                whisker.lineWidth = 2.0
                whisker.lineCap = .round
                headNode.addChild(whisker)
            }
        }
        
        let nose = SKShapeNode(ellipseOf: CGSize(width: 14, height: 10))
        nose.fillColor = UIColor(red: 0.96, green: 0.50, blue: 0.56, alpha: 1.0)
        nose.strokeColor = .clear
        nose.position = CGPoint(x: 0, y: -9)
        headNode.addChild(nose)
        
        let mouthPath = CGMutablePath()
        mouthPath.move(to: CGPoint(x: -10, y: -22))
        mouthPath.addQuadCurve(to: CGPoint(x: 0, y: -18), control: CGPoint(x: -5, y: -28))
        mouthPath.addQuadCurve(to: CGPoint(x: 10, y: -22), control: CGPoint(x: 5, y: -28))
        let mouth = SKShapeNode(path: mouthPath)
        mouth.strokeColor = breed.accent
        mouth.lineWidth = 2.2
        mouth.lineCap = .round
        headNode.addChild(mouth)
        
        return Cat2DNodes(
            root: root, body: bodyNode, head: headNode, tail: tail,
            leftPupil: leftEye.pupil, rightPupil: rightEye.pupil,
            leftEyelid: leftEye.lid, rightEyelid: rightEye.lid,
            leftPaw: leftPaw, rightPaw: rightPaw,
            baseHeadPos: baseHeadPos
        )
    }


     
    private static func makeTorso(for pose: CatPose, breed: CatBreed) -> SKShapeNode {
        let path = CGMutablePath()
        let w: CGFloat = breed.fluffy ? 82 : 70
        
        switch pose {
        case .sitting:
            path.move(to: CGPoint(x: -w, y: -90))
            path.addCurve(to: CGPoint(x: -w * 0.6, y: 20), control1: CGPoint(x: -w * 1.1, y: -45), control2: CGPoint(x: -w * 0.8, y: 0))
            path.addQuadCurve(to: CGPoint(x: w * 0.6, y: 20), control: CGPoint(x: 0, y: 32))
            path.addCurve(to: CGPoint(x: w, y: -90), control1: CGPoint(x: w * 0.8, y: 0), control2: CGPoint(x: w * 1.1, y: -45))
            path.addQuadCurve(to: CGPoint(x: -w, y: -90), control: CGPoint(x: 0, y: -104))
        case .lying:
            path.addRoundedRect(in: CGRect(x: -85, y: -92, width: 195, height: 86), cornerWidth: 42, cornerHeight: 42)
        case .sleeping:
            path.addEllipse(in: CGRect(x: -95, y: -96, width: 205, height: 112))
        case .stretching:
            path.move(to: CGPoint(x: -85, y: -88))
            path.addCurve(to: CGPoint(x: 95, y: 12), control1: CGPoint(x: -20, y: -80), control2: CGPoint(x: 35, y: 25))
            path.addCurve(to: CGPoint(x: 110, y: -88), control1: CGPoint(x: 125, y: -5), control2: CGPoint(x: 125, y: -65))
            path.addQuadCurve(to: CGPoint(x: -85, y: -88), control: CGPoint(x: 15, y: -96))
        }
        path.closeSubpath()
        
        let torso = SKShapeNode(path: path)
        torso.fillColor = breed.fur
        torso.strokeColor = breed.accent.withAlphaComponent(0.45)
        torso.lineWidth = 3
        return torso
    }
    
    private static func makeTail(for pose: CatPose, breed: CatBreed) -> SKShapeNode {
        let p = CGMutablePath()
        switch pose {
        case .sitting:
            p.move(to: CGPoint(x: 36, y: -82))
            p.addCurve(to: CGPoint(x: 116, y: -6), control1: CGPoint(x: 96, y: -96), control2: CGPoint(x: 130, y: -46))
        case .lying:
            p.move(to: CGPoint(x: 95, y: -72))
            p.addCurve(to: CGPoint(x: 155, y: -25), control1: CGPoint(x: 135, y: -80), control2: CGPoint(x: 165, y: -55))
        case .sleeping:
            p.move(to: CGPoint(x: 85, y: -65))
            p.addCurve(to: CGPoint(x: -55, y: -88), control1: CGPoint(x: 95, y: -105), control2: CGPoint(x: 10, y: -108))
        case .stretching:
            p.move(to: CGPoint(x: 96, y: -15))
            p.addCurve(to: CGPoint(x: 125, y: 78), control1: CGPoint(x: 125, y: 15), control2: CGPoint(x: 105, y: 55))
        }
        let tail = SKShapeNode(path: p)
        tail.strokeColor = breed.accent
        tail.lineWidth = breed.fluffy ? 28 : 19
        tail.lineCap = .round
        
        let wagL = SKAction.rotate(toAngle: 0.08, duration: 1.0)
        let wagR = SKAction.rotate(toAngle: -0.08, duration: 1.0)
        tail.run(SKAction.repeatForever(SKAction.sequence([wagL, wagR])))
        return tail
    }
    
    private static func positionPaws(for pose: CatPose, left: SKNode, right: SKNode) {
        switch pose {
        case .sitting:
            left.position = CGPoint(x: -34, y: -90)
            right.position = CGPoint(x: 34, y: -90)
        case .lying:
            left.position = CGPoint(x: -95, y: -86)
            right.position = CGPoint(x: -55, y: -92)
        case .sleeping:
            left.position = CGPoint(x: -45, y: -84)
            right.position = CGPoint(x: 15, y: -86)
        case .stretching:
            left.position = CGPoint(x: -112, y: -86)
            right.position = CGPoint(x: -76, y: -90)
        }
    }
    
    private static func makePaw(fur: UIColor, accent: UIColor) -> SKNode {
        let node = SKNode()
        let paw = SKShapeNode(ellipseOf: CGSize(width: 38, height: 24))
        paw.fillColor = fur
        paw.strokeColor = accent.withAlphaComponent(0.45)
        paw.lineWidth = 2.2
        node.addChild(paw)
        
        for i in -1...1 {
            let toe = SKShapeNode(circleOfRadius: 3.2)
            toe.fillColor = UIColor(red: 0.96, green: 0.65, blue: 0.70, alpha: 0.85)
            toe.strokeColor = .clear
            toe.position = CGPoint(x: CGFloat(i * 8), y: -4)
            node.addChild(toe)
        }
        return node
    }
    
    private static func makeEar(outer: UIColor, folded: Bool, scale: CGFloat) -> SKNode {
        let node = SKNode()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -23 * scale, y: -14))
        path.addQuadCurve(to: CGPoint(x: 0, y: 36 * scale), control: CGPoint(x: -15 * scale, y: 23 * scale))
        path.addQuadCurve(to: CGPoint(x: 23 * scale, y: -14), control: CGPoint(x: 15 * scale, y: 23 * scale))
        path.closeSubpath()
        
        let ear = SKShapeNode(path: path)
        ear.fillColor = outer
        ear.strokeColor = .clear
        node.addChild(ear)
        
        let inner = SKShapeNode(ellipseOf: CGSize(width: 19 * scale, height: 25 * scale))
        inner.fillColor = UIColor(red: 0.98, green: 0.72, blue: 0.76, alpha: 1.0)
        inner.strokeColor = .clear
        inner.position = CGPoint(x: 0, y: 5 * scale)
        node.addChild(inner)
        
        if folded { node.yScale = 0.55 }
        return node
    }
    
    private static func makeEye(irisColor: UIColor, furColor: UIColor, closed: Bool) -> (container: SKNode, pupil: SKShapeNode, lid: SKShapeNode) {
        let container = SKNode()
        let white = SKShapeNode(circleOfRadius: 14.5)
        white.fillColor = .white
        white.strokeColor = UIColor.black.withAlphaComponent(0.18)
        white.lineWidth = 1.5
        container.addChild(white)
        
        let iris = SKShapeNode(circleOfRadius: 11)
        iris.fillColor = irisColor
        iris.strokeColor = .clear
        container.addChild(iris)
        
        let pupil = SKShapeNode(ellipseOf: CGSize(width: 7.5, height: 15))
        pupil.fillColor = .black
        pupil.strokeColor = .clear
        iris.addChild(pupil)
        
        let shine = SKShapeNode(circleOfRadius: 3.2)
        shine.fillColor = .white
        shine.strokeColor = .clear
        shine.position = CGPoint(x: -3.2, y: 4.2)
        pupil.addChild(shine)
        
        let lid = SKShapeNode(ellipseOf: CGSize(width: 31, height: 31))
        lid.fillColor = furColor
        lid.strokeColor = .clear
        lid.yScale = closed ? 1.0 : 0.05
        lid.position = closed ? .zero : CGPoint(x: 0, y: 11)
        container.addChild(lid)
        
        return (container, pupil, lid)
    }
}
