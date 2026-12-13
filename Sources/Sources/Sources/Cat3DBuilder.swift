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
        
        let tail = CatParts.makeTail(for: pose, breed: breed)
        root.addChild(tail)
        
        let bodyNode = SKNode()
        root.addChild(bodyNode)
        
        let torso = CatParts.makeTorso(for: pose, breed: breed)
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
        
        let leftPaw = CatParts.makePaw(fur: breed.fur, accent: breed.accent)
        let rightPaw = CatParts.makePaw(fur: breed.fur, accent: breed.accent)
        CatParts.positionPaws(for: pose, left: leftPaw, right: rightPaw)
        bodyNode.addChild(leftPaw)
        bodyNode.addChild(rightPaw)
        
        let bIn = SKAction.scaleY(to: 1.03, duration: 1.2)
        let bOut = SKAction.scaleY(to: 1.0, duration: 1.2)
        torso.run(SKAction.repeatForever(SKAction.sequence([bIn, bOut])))
        
        let headData = CatParts.makeHead(breed: breed, pose: pose)
        root.addChild(headData.head)
        
        return Cat2DNodes(
            root: root, body: bodyNode, head: headData.head, tail: tail,
            leftPupil: headData.leftPupil, rightPupil: headData.rightPupil,
            leftEyelid: headData.leftLid, rightEyelid: headData.rightLid,
            leftPaw: leftPaw, rightPaw: rightPaw,
            baseHeadPos: headData.basePos
        )
    }
}
