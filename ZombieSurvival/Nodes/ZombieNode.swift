import SpriteKit

class ZombieNode: SKNode {

    let zombieType: ZombieType
    var health: CGFloat
    var isDead: Bool { health <= 0 }

    private let body: SKShapeNode
    private let healthBarBG: SKShapeNode
    private var healthBarFill: SKShapeNode

    /// The node this zombie is currently targeting (WallNode, BaseNode, or PlayerNode)
    weak var currentTarget: SKNode?
    var lastAttackTime: TimeInterval = 0

    init(type: ZombieType) {
        self.zombieType = type
        self.health = type.maxHealth

        let size = type.size
        body = SKShapeNode(rectOf: size, cornerRadius: size.width * 0.25)
        body.fillColor = type.color
        body.strokeColor = type.color.withAlphaComponent(0.5)
        body.lineWidth = 1.5

        // Eyes
        let eyeL = SKShapeNode(circleOfRadius: 3)
        eyeL.fillColor = .white
        eyeL.position = CGPoint(x: -5, y: 4)
        body.addChild(eyeL)

        let eyeR = SKShapeNode(circleOfRadius: 3)
        eyeR.fillColor = .white
        eyeR.position = CGPoint(x: 5, y: 4)
        body.addChild(eyeR)

        let barW: CGFloat = 24
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barW, height: 4), cornerRadius: 2)
        healthBarBG.fillColor = UIColor(white: 0.15, alpha: 0.9)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: size.height / 2 + 6)

        healthBarFill = SKShapeNode(rectOf: CGSize(width: barW, height: 4), cornerRadius: 2)
        healthBarFill.fillColor = UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
        healthBarFill.strokeColor = .clear
        healthBarFill.position = CGPoint(x: 0, y: size.height / 2 + 6)

        super.init()

        addChild(body)
        addChild(healthBarBG)
        addChild(healthBarFill)

        let physBody = SKPhysicsBody(rectangleOf: size)
        physBody.isDynamic = true
        physBody.affectedByGravity = false
        physBody.allowsRotation = false
        physBody.linearDamping = 5
        physBody.categoryBitMask    = PhysicsCategory.zombie
        physBody.contactTestBitMask = PhysicsCategory.bullet | PhysicsCategory.wall | PhysicsCategory.base
        physBody.collisionBitMask   = PhysicsCategory.zombie
        self.physicsBody = physBody
    }

    required init?(coder: NSCoder) { fatalError() }

    func takeDamage(_ amount: CGFloat) {
        guard !isDead else { return }
        health = max(0, health - amount)
        updateHealthBar()

        let flash = SKAction.sequence([
            .colorize(with: .white, colorBlendFactor: 0.9, duration: 0.05),
            .colorize(withColorBlendFactor: 0, duration: 0.1)
        ])
        body.run(flash)
    }

    /// Move toward a target point at this zombie's speed.
    func moveToward(point target: CGPoint, deltaTime: CGFloat) {
        let dx = target.x - position.x
        let dy = target.y - position.y
        let dist = sqrt(dx * dx + dy * dy)
        guard dist > 1 else { return }
        let nx = dx / dist
        let ny = dy / dist
        position.x += nx * zombieType.speed * deltaTime
        position.y += ny * zombieType.speed * deltaTime

        // Face movement direction
        zRotation = atan2(ny, nx) - .pi / 2
    }

    func canAttack(at time: TimeInterval) -> Bool {
        time - lastAttackTime >= zombieType.attackInterval
    }

    func didAttack(at time: TimeInterval) {
        lastAttackTime = time
        let lunge = SKAction.sequence([
            .scale(to: 1.15, duration: 0.08),
            .scale(to: 1.0,  duration: 0.08)
        ])
        run(lunge)
    }

    func die(onComplete: @escaping () -> Void) {
        physicsBody = nil
        let pop = SKAction.sequence([
            .scale(to: 1.4, duration: 0.1),
            .fadeOut(withDuration: 0.15),
            .removeFromParent(),
            .run(onComplete)
        ])
        run(pop)
    }

    private func updateHealthBar() {
        let ratio = max(0, health / zombieType.maxHealth)
        healthBarFill.xScale = ratio
    }
}
