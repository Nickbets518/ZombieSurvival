import SpriteKit

class BulletNode: SKShapeNode {

    var damage: CGFloat = 20

    init(damage: CGFloat, velocity: CGVector) {
        self.damage = damage
        super.init()

        let radius: CGFloat = 4
        let circle = SKShapeNode(circleOfRadius: radius)
        // We ARE a shape node, configure self
        path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2), transform: nil)
        fillColor = UIColor(red: 1.0, green: 0.9, blue: 0.2, alpha: 1)
        strokeColor = UIColor(red: 1.0, green: 0.6, blue: 0.0, alpha: 1)
        lineWidth = 1
        _ = circle  // suppress warning

        let physBody = SKPhysicsBody(circleOfRadius: radius)
        physBody.isDynamic = true
        physBody.affectedByGravity = false
        physBody.velocity = velocity
        physBody.linearDamping = 0
        physBody.categoryBitMask    = PhysicsCategory.bullet
        physBody.contactTestBitMask = PhysicsCategory.zombie
        physBody.collisionBitMask   = PhysicsCategory.none
        self.physicsBody = physBody

        // Auto-remove after 2 seconds
        run(.sequence([.wait(forDuration: 2.0), .removeFromParent()]))
    }

    required init?(coder: NSCoder) { fatalError() }
}
