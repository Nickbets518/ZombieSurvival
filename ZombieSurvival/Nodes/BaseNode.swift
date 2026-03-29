import SpriteKit

class BaseNode: SKNode {

    static let maxHealth: CGFloat = 300

    private let bodySprite: SKShapeNode
    private var fillBar: SKShapeNode
    private let healthBarBG: SKShapeNode
    private let label: SKLabelNode

    private let barWidth: CGFloat = 60

    var health: CGFloat = maxHealth {
        didSet { updateHealthBar() }
    }

    var isDestroyed: Bool { health <= 0 }

    override init() {
        let size = CGSize(width: 70, height: 70)

        bodySprite = SKShapeNode(rectOf: size, cornerRadius: 6)
        bodySprite.fillColor = UIColor(red: 0.1, green: 0.3, blue: 0.7, alpha: 1)
        bodySprite.strokeColor = UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1)
        bodySprite.lineWidth = 2

        label = SKLabelNode(text: "HQ")
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 18
        label.fontColor = .white
        label.verticalAlignmentMode = .center

        let barWidth: CGFloat = 60
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barWidth, height: 6), cornerRadius: 2)
        healthBarBG.fillColor = UIColor(white: 0.2, alpha: 0.8)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: 44)

        fillBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: 6), cornerRadius: 2)
        fillBar.fillColor = UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
        fillBar.strokeColor = .clear
        fillBar.position = CGPoint(x: 0, y: 44)

        super.init()

        addChild(bodySprite)
        addChild(label)
        addChild(healthBarBG)
        addChild(fillBar)

        let physBody = SKPhysicsBody(rectangleOf: size)
        physBody.isDynamic = false
        physBody.categoryBitMask    = PhysicsCategory.base
        physBody.contactTestBitMask = PhysicsCategory.zombie
        physBody.collisionBitMask   = PhysicsCategory.none
        self.physicsBody = physBody
    }

    required init?(coder: NSCoder) { fatalError() }

    func takeDamage(_ amount: CGFloat) {
        health = max(0, health - amount)
        let flash = SKAction.sequence([
            .colorize(with: .red, colorBlendFactor: 0.8, duration: 0.1),
            .colorize(withColorBlendFactor: 0, duration: 0.15)
        ])
        bodySprite.run(flash)
    }

    func fullRepair() {
        health = BaseNode.maxHealth
    }

    private func updateHealthBar() {
        let ratio = max(0, health / BaseNode.maxHealth)
        fillBar.xScale = ratio
        let color: UIColor = ratio > 0.5
            ? UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
            : ratio > 0.25
            ? UIColor(red: 1.0, green: 0.7, blue: 0.0, alpha: 1)
            : UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
        fillBar.fillColor = color
        // Anchor fill bar to left edge
        fillBar.position = CGPoint(x: -(barWidth * (1 - ratio)) / 2, y: 44)
    }
}
