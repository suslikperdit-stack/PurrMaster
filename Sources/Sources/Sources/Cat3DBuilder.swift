import SceneKit
import UIKit

struct CatNodes {
    let body: SCNNode
    let head: SCNNode
    let tail: SCNNode
    let leftEyelid: SCNNode
    let rightEyelid: SCNNode
    let leftPaw: SCNNode
    let rightPaw: SCNNode
}

enum Cat3DBuilder {
    static func build(breed: CatBreed, pose: CatPose, into root: SCNNode) -> CatNodes {
        root.childNodes.forEach { $0.removeFromParentNode() }
        
        let furMat = SCNMaterial()
        furMat.diffuse.contents = breed.fur
        furMat.roughness.contents = 0.9
        
        let accentMat = SCNMaterial()
        accentMat.diffuse.contents = breed.accent
        accentMat.roughness.contents = 0.9
        
        let whiteMat = SCNMaterial()
        whiteMat.diffuse.contents = UIColor.white.withAlphaComponent(0.85)
        
        let bodyNode = SCNNode()
        root.addChildNode(bodyNode)
        
        let r: CGFloat = breed.fluffy ? 0.48 : 0.40
        let torsoGeo = SCNCapsule(capRadius: r, height: 1.15)
        torsoGeo.materials = [furMat]
        bodyNode.addChildNode(SCNNode(geometry: torsoGeo))
        
        let chestGeo = SCNSphere(radius: r * 0.78)
        chestGeo.materials = [whiteMat]
        let chest = SCNNode(geometry: chestGeo)
        chest.position = SCNVector3(0, 0.18, r * 0.45)
        bodyNode.addChildNode(chest)
        
        let leftPawPivot = makeFrontLeg(side: -1.0, furMat: furMat, whiteMat: whiteMat)
        bodyNode.addChildNode(leftPawPivot)
        
        let rightPawPivot = makeFrontLeg(side: 1.0, furMat: furMat, whiteMat: whiteMat)
        bodyNode.addChildNode(rightPawPivot)
        
        let tailNode = SCNNode()
        tailNode.position = SCNVector3(0, -0.35, -0.38)
        let tailGeo = SCNCapsule(capRadius: breed.fluffy ? 0.11 : 0.065, height: 0.85)
        tailGeo.materials = [accentMat]
        let tailMesh = SCNNode(geometry: tailGeo)
        tailMesh.position = SCNVector3(0, 0.35, -0.15)
        tailMesh.eulerAngles = SCNVector3(-0.55, 0, 0)
        tailNode.addChildNode(tailMesh)
        bodyNode.addChildNode(tailNode)
        
        let wagL = SCNAction.rotateTo(x: 0, y: 0, z: 0.3, duration: 0.9)
        let wagR = SCNAction.rotateTo(x: 0, y: 0, z: -0.3, duration: 0.9)
        tailNode.runAction(SCNAction.repeatForever(SCNAction.sequence([wagL, wagR])))
        let headNode = SCNNode()
        let hr: CGFloat = breed.fluffy ? 0.43 : 0.38
        let skullGeo = SCNSphere(radius: hr)
        skullGeo.materials = [furMat]
        let skull = SCNNode(geometry: skullGeo)
        skull.scale = SCNVector3(1.12, 0.94, 0.98)
        headNode.addChildNode(skull)
        
        for side in [-1.0, 1.0] {
            let cheek = SCNNode(geometry: SCNSphere(radius: 0.11))
            cheek.geometry?.materials = [whiteMat]
            cheek.position = SCNVector3(Float(side * 0.09), -0.09, Float(hr * 0.88))
            headNode.addChildNode(cheek)
            
            for w in [-1, 0, 1] {
                let whisker = SCNNode(geometry: SCNCylinder(radius: 0.004, height: 0.32))
                whisker.geometry?.materials = [whiteMat]
                whisker.position = SCNVector3(Float(side * 0.24), Float(-0.08 + Double(w) * 0.03), Float(hr * 0.85))

                whisker.eulerAngles = SCNVector3(0, 0, Float(side * 1.45 + Double(w) * 0.12))
                headNode.addChildNode(whisker)
            }
        }
        
        for side in [-1.0, 1.0] {
            let earPivot = SCNNode()
            earPivot.position = SCNVector3(Float(side * 0.24), Float(hr * 0.78), 0.0)
            earPivot.eulerAngles = SCNVector3(0.08, 0, Float(-side * 0.32))
            
            let earScale: Float = breed.bigEars ? 1.35 : 1.0
            let earGeo = SCNCapsule(capRadius: 0.085, height: CGFloat(0.28 * earScale))
            earGeo.materials = [accentMat]
            let earMesh = SCNNode(geometry: earGeo)
            earMesh.scale = SCNVector3(1.2, 1.0, 0.45)
            earMesh.position = SCNVector3(0, 0.10, 0)
            earPivot.addChildNode(earMesh)
            
            if breed.foldedEars {
                earPivot.eulerAngles = SCNVector3(0.95, 0, Float(-side * 0.55))
            }
            headNode.addChildNode(earPivot)
        }
        
        let leftEye = makeEye(color: breed.eyes)
        leftEye.node.position = SCNVector3(-0.15, 0.05, Float(hr * 0.86))
        headNode.addChildNode(leftEye.node)
        
        let rightEye = makeEye(color: breed.eyes)
        rightEye.node.position = SCNVector3(0.15, 0.05, Float(hr * 0.86))
        headNode.addChildNode(rightEye.node)
        
        let nose = SCNNode(geometry: SCNSphere(radius: 0.04))
        nose.geometry?.firstMaterial?.diffuse.contents = UIColor.systemPink
        nose.scale = SCNVector3(1.2, 0.8, 0.8)
        nose.position = SCNVector3(0, -0.04, Float(hr * 0.98))
        headNode.addChildNode(nose)
        
        applyPose(pose, body: bodyNode, head: headNode, leftLid: leftEye.lid, rightLid: rightEye.lid)
        root.addChildNode(headNode)
        
        return CatNodes(body: bodyNode, head: headNode, tail: tailNode, leftEyelid: leftEye.lid, rightEyelid: rightEye.lid, leftPaw: leftPawPivot, rightPaw: rightPawPivot)
    }
    
    private static func makeFrontLeg(side: Double, furMat: SCNMaterial, whiteMat: SCNMaterial) -> SCNNode {
        let pivot = SCNNode()
        pivot.position = SCNVector3(Float(side * 0.22), -0.05, 0.28)
        
        let leg = SCNNode(geometry: SCNCapsule(capRadius: 0.10, height: 0.48))
        leg.geometry?.materials = [furMat]
        leg.position = SCNVector3(0, -0.20, 0)
        pivot.addChildNode(leg)
        
        let paw = SCNNode(geometry: SCNSphere(radius: 0.11))
        paw.geometry?.materials = [whiteMat]
        paw.scale = SCNVector3(1.0, 0.65, 1.25)
        paw.position = SCNVector3(0, -0.43, 0.06)
        pivot.addChildNode(paw)
        
        return pivot
    }
    
    private static func makeEye(color: UIColor) -> (node: SCNNode, lid: SCNNode) {
        let container = SCNNode()
        let iris = SCNNode(geometry: SCNSphere(radius: 0.062))
        iris.geometry?.firstMaterial?.diffuse.contents = color
        iris.geometry?.firstMaterial?.specular.contents = UIColor.white
        container.addChildNode(iris)
        
        let pupil = SCNNode(geometry: SCNSphere(radius: 0.034))
        pupil.geometry?.firstMaterial?.diffuse.contents = UIColor.black
        pupil.position = SCNVector3(0, 0, 0.038)
        pupil.scale = SCNVector3(0.6, 1.25, 0.5)
        container.addChildNode(pupil)
        
        let lid = SCNNode(geometry: SCNSphere(radius: 0.066))
        lid.geometry?.firstMaterial?.diffuse.contents = UIColor.darkGray
        lid.scale = SCNVector3(1.05, 0.05, 1.05)
        lid.position = SCNVector3(0, 0.04, 0.01)
        container.addChildNode(lid)
        
        return (container, lid)
    }
    
    private static func applyPose(_ pose: CatPose, body: SCNNode, head: SCNNode, leftLid: SCNNode, rightLid: SCNNode) {
        switch pose {
        case .sitting:
            body.position = SCNVector3(0, 0.58, 0)
            body.eulerAngles = SCNVector3(0.22, 0, 0)
            head.position = SCNVector3(0, 1.18, 0.22)
            head.eulerAngles = SCNVector3(0, 0, 0)
        case .lying:
            body.position = SCNVector3(0, 0.34, 0)
            body.eulerAngles = SCNVector3(1.35, 0, 0)
            head.position = SCNVector3(0, 0.62, 0.55)
            head.eulerAngles = SCNVector3(-0.1, 0.15, 0)
        case .sleeping:
            body.position = SCNVector3(0, 0.32, 0)
            body.eulerAngles = SCNVector3(1.45, 0.4, 0.3)
            head.position = SCNVector3(0.18, 0.45, 0.42)
            head.eulerAngles = SCNVector3(0.2, -0.5, 0.35)
            leftLid.scale = SCNVector3(1.05, 1.0, 1.05)
            rightLid.scale = SCNVector3(1.05, 1.0, 1.05)
        case .stretching:
            body.position = SCNVector3(0, 0.48, -0.1)
            body.eulerAngles = SCNVector3(0.85, 0, 0)
            head.position = SCNVector3(0, 0.52, 0.58)
            head.eulerAngles = SCNVector3(-0.25, 0, 0)
        }
    }
}
