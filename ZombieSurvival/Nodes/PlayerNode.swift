import SpriteKit

class PlayerNode: SKNode {

    static let maxHealth: CGFloat = 150
    static let attackDamage: CGFloat = 35
    static let attackRange: CGFloat  = 50
    static let attackCooldown: TimeInterval = 0.5

    private let body: SKShapeNode
    private let gun: SKShapeNode
    private let healthBarBG: SKShapeNode
    private var healthBarFill: SKShapeNode

    var health: CGFloat = maxHealth { didSet { updateHealthBar() } }
    var isDead: Bool { health <= 0 }
    var lastAttackTime: TimeInterval = 0

    override init() {
        body = SKShapeNode(circleOfRadius: 14)
        body.fillColor = UIColor(red: 0.1, green: 0.7, blue: 0.2, alpha: 1)
        body.strokeColor = UIColor(red: 0.4, green: 1.0, blue: 0.5, alpha: 1)
        body.lineWidth = 2

        gun = SKShapeNode(rectOf: CGSize(width: 5, height: 18), cornerRadius: 2)
        gun.fillColor = UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1)
        gun.strokeColor = .clear
        gun.position = CGPoint(x: 0, y: 16)

        let barW: CGFloat = 30
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barW, height: 5), cornerRadius: 2)
        healthBarBG.fillColor = UIColor(white: 0.15, alpha: 0.9)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: 24)

        healthBarFill = SKShapeNode(rectOf: CGSize(width: barW, height: 5), cornerRadius: 2)
        healthBarFill.fillColor = UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
        healthBarFill.strokeColor = .clear
        healthBarFill.position = CGPoint(x: 0, y: 24)

        super.init()
        addChild(body)
        addChild(gun)
        addChild(healthBarBG)
        addChild(healthBarFill)

        let physBody = SKPhysicsBody(circleOfRadius: 14)
        physBody.isDynamic = true
        physBody.affectedByGravity = false
        physBody.allowsRotation = false
        physBody.linearDamping = 15
        physBody.categoryBitMask    = PhysicsCategory.player
        physBody.contactTestBitMask = PhysicsCategory.zombie
        physBody.collisionBitMask   = PhysicsCategory.none
        self.physicsBody = physBody
    }

    required init?(coder: NSCoder) { fatalError() }

    func move(toward target: CGPoint, speed: CGFloat = 160, deltaTime: CGFloat) {
        let dx = target.x - position.x
        let dy = target.y - position.y
        let dist = sqrt(dx * dx + dy * dy)
        guard dist > 4 else { return }
        let nx = dx / dist
        let ny = dy / dist
        position.x += nx * speed * deltaTime
        position.y += ny * speed * deltaTime
        zRotation = atan2(ny, nx) - .pi / 2
    }

    func takeDamage(_ amount: CGFloat) {
        guard !isDead else { return }
        health = max(0, health - amount)
        let flash = SKAction.sequence([
            .colorize(with: .red, colorBlendFactor: 0.8, duration: 0.1),
            .colorize(withColorBlendFactor: 0, duration: 0.2)
        ])
        body.run(flash)
    }

    func canAttack(at time: TimeInterval) -> Bool {
        time - lastAttackTime >= PlayerNode.attackCooldown
    }

    func attackAnimation() {
        let kick = SKAction.sequence([
            .scale(to: 1.1, duration: 0.06),
            .scale(to: 1.0, duration: 0.06)
        ])
        run(kick)
    }

    func fullHeal() {
        health = PlayerNode.maxHealth
    }

    private func updateHealthBar() {
        let ratio = max(0, health / PlayerNode.maxHealth)
        healthBarFill.xScale = ratio
        healthBarFill.fillColor = ratio > 0.5
            ? UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
            : ratio > 0.25
            ? UIColor(red: 1.0, green: 0.7, blue: 0.0, alpha: 1)
            : UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
    }
}
