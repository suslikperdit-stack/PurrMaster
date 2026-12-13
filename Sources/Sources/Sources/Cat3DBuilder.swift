import SceneKit
import UIKit

struct CatNodes {
    let head: SCNNode
    let tail: SCNNode
    let leftEye: SCNNode
    let rightEye: SCNNode
}

enum Cat3DBuilder {
    static func build(breed: CatBreed, into root: SCNNode) -> CatNodes {
        root.childNodes.forEach { $0.removeFromParentNode() }
        root.position = SCNVector3(0, 0, 0)
        root.eulerAngles = SCNVector3(0, 0, 0)
        
        let furMat = SCNMaterial()
        furMat.diffuse.contents = breed.furColor
        furMat.roughness.contents = 0.85
        
        let accentMat = SCNMaterial()
        accentMat.diffuse.contents = breed.darkAccentColor
        accentMat.roughness.contents = 0.85
        
        let bodyRadius: CGFloat = breed.isFluffy ? 0.52 : 0.44
        let bodyGeo = SCNCapsule(capRadius: bodyRadius, height: 1.15)
        bodyGeo.materials = [furMat]
        let bodyNode = SCNNode(geometry: bodyGeo)
        bodyNode.position = SCNVector3(0, 0.55, 0)
        bodyNode.eulerAngles = SCNVector3(0.25, 0, 0)
        root.addChildNode(bodyNode)
        
        let pawOffsets = [
            SCNVector3(-0.22, 0.12, 0.38), SCNVector3(0.22, 0.12, 0.38),
            SCNVector3(-0.28, 0.12, -0.22), SCNVector3(0.28, 0.12, -0.22)
        ]
        for pos in pawOffsets {
            let pawGeo = SCNSphere(radius: 0.14)
            pawGeo.materials = [breed.name.contains("Сиамская") ? accentMat : furMat]
            let paw = SCNNode(geometry: pawGeo)
            paw.scale = SCNVector3(1.0, 0.75, 1.3)
            paw.position = pos
            root.addChildNode(paw)
        }
        
        let tailNode = SCNNode()
        tailNode.position = SCNVector3(0, 0.35, -0.45)
        let tailGeo = SCNCapsule(capRadius: breed.isFluffy ? 0.11 : 0.07, height: 0.85)
        tailGeo.materials = [accentMat]
        let tailMesh = SCNNode(geometry: tailGeo)
        tailMesh.position = SCNVector3(0, 0.35, -0.15)
        tailMesh.eulerAngles = SCNVector3(-0.5, 0, 0)
        tailNode.addChildNode(tailMesh)
        root.addChildNode(tailNode)
        
        let wagL = SCNAction.rotateTo(x: 0, y: 0, z: 0.35, duration: 0.8)
        let wagR = SCNAction.rotateTo(x: 0, y: 0, z: -0.35, duration: 0.8)
        tailNode.runAction(SCNAction.repeatForever(SCNAction.sequence([wagL, wagR])))
        
        let headNode = SCNNode()
        headNode.position = SCNVector3(0, 1.18, 0.25)
        root.addChildNode(headNode)
        
        let headGeo = SCNSphere(radius: breed.isFluffy ? 0.46 : 0.41)
        headGeo.materials = [furMat]
        let headMesh = SCNNode(geometry: headGeo)
        headMesh.scale = SCNVector3(1.08, 0.96, 1.0)
        headNode.addChildNode(headMesh)
        
        if breed.name.contains("Сиамская") {
            let maskGeo = SCNSphere(radius: 0.26)
            maskGeo.materials = [accentMat]
            let mask = SCNNode(geometry: maskGeo)
            mask.position = SCNVector3(0, -0.05, 0.24)
            mask.scale = SCNVector3(1.1, 0.9, 0.8)
            headNode.addChildNode(mask)
        }
        
        for side in [-1.0, 1.0] {
            let earGeo = SCNCone(topRadius: 0.01, bottomRadius: 0.15, height: 0.32)
            earGeo.materials = [accentMat]
            let ear = SCNNode(geometry: earGeo)
            ear.position = SCNVector3(Float(side * 0.25), 0.38, 0.02)
            ear.eulerAngles = SCNVector3(0.1, 0, Float(-side * 0.32))
            headNode.addChildNode(ear)
        }
        
        let leftEye = makeEye(color: breed.eyeColor)
        leftEye.position = SCNVector3(-0.16, 0.06, 0.36)
        headNode.addChildNode(leftEye)
        
        let rightEye = makeEye(color: breed.eyeColor)
        rightEye.position = SCNVector3(0.16, 0.06, 0.36)
        headNode.addChildNode(rightEye)
        
        let noseGeo = SCNSphere(radius: 0.045)
        noseGeo.firstMaterial?.diffuse.contents = UIColor.systemPink
        let nose = SCNNode(geometry: noseGeo)
        nose.position = SCNVector3(0, -0.05, 0.41)
        headNode.addChildNode(nose)
        
        let bIn = SCNAction.scale(to: 1.03, duration: 1.2)
        let bOut = SCNAction.scale(to: 1.0, duration: 1.2)
        bodyNode.runAction(SCNAction.repeatForever(SCNAction.sequence([bIn, bOut])))
        
        return CatNodes(head: headNode, tail: tailNode, leftEye: leftEye, rightEye: rightEye)
    }
    
    private static func makeEye(color: UIColor) -> SCNNode {
        let container = SCNNode()
        let irisGeo = SCNSphere(radius: 0.065)
        irisGeo.firstMaterial?.diffuse.contents = color
        irisGeo.firstMaterial?.specular.contents = UIColor.white
        container.addChildNode(SCNNode(geometry: irisGeo))
        
        let pupilGeo = SCNSphere(radius: 0.035)
        pupilGeo.firstMaterial?.diffuse.contents = UIColor.black
        let pupil = SCNNode(geometry: pupilGeo)
        pupil.position = SCNVector3(0, 0, 0.04)
        pupil.scale = SCNVector3(0.65, 1.2, 0.5)
        container.addChildNode(pupil)
        return container
    }
}
