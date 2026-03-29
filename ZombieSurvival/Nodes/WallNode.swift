import SpriteKit

class WallNode: SKNode {

    enum WallSide: String {
        case top, bottom, left, right
    }

    static let maxHealth: CGFloat = 120
    static let repairCost: Int = 20

    let side: WallSide
    private let body: SKShapeNode
    private let healthBarFill: SKShapeNode
    private let healthBarBG: SKShapeNode

    var health: CGFloat = maxHealth {
        didSet { updateHealthBar() }
    }
    var isDestroyed: Bool { health <= 0 }

    init(side: WallSide) {
        self.side = side

        let isHorizontal = (side == .top || side == .bottom)
        let wallSize = isHorizontal
            ? CGSize(width: 180, height: 16)
            : CGSize(width: 16, height: 180)

        body = SKShapeNode(rectOf: wallSize, cornerRadius: 3)
        body.fillColor = UIColor(red: 0.55, green: 0.45, blue: 0.3, alpha: 1)
        body.strokeColor = UIColor(red: 0.7, green: 0.6, blue: 0.4, alpha: 1)
        body.lineWidth = 1.5

        let barW: CGFloat = 40
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barW, height: 5), cornerRadius: 2)
        healthBarBG.fillColor = UIColor(white: 0.2, alpha: 0.8)
        healthBarBG.strokeColor = .clear

        healthBarFill = SKShapeNode(rectOf: CGSize(width: barW, height: 5), cornerRadius: 2)
        healthBarFill.fillColor = UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
        healthBarFill.strokeColor = .clear

        super.init()

        // Offset health bar above the wall
        let barOffset: CGFloat = isHorizontal ? 14 : 0
        healthBarBG.position   = CGPoint(x: 0, y: barOffset)
        healthBarFill.position = CGPoint(x: 0, y: barOffset)

        addChild(body)
        addChild(healthBarBG)
        addChild(healthBarFill)

        let physBody = SKPhysicsBody(rectangleOf: wallSize)
        physBody.isDynamic = false
        physBody.categoryBitMask    = PhysicsCategory.wall
        physBody.contactTestBitMask = PhysicsCategory.zombie
        physBody.collisionBitMask   = PhysicsCategory.none
        self.physicsBody = physBody
    }

    required init?(coder: NSCoder) { fatalError() }

    func takeDamage(_ amount: CGFloat) {
        guard !isDestroyed else { return }
        health = max(0, health - amount)
        if isDestroyed { showDestroyed() }
        flashDamage()
    }

    func repair(to amount: CGFloat = maxHealth) {
        health = min(maxHealth, amount)
        body.fillColor = UIColor(red: 0.55, green: 0.45, blue: 0.3, alpha: 1)
        body.alpha = 1.0
    }

    private func showDestroyed() {
        body.fillColor = UIColor(red: 0.3, green: 0.2, blue: 0.1, alpha: 1)
        body.alpha = 0.5
    }

    private func flashDamage() {
        let flash = SKAction.sequence([
            .colorize(with: .red, colorBlendFactor: 0.9, duration: 0.08),
            .colorize(withColorBlendFactor: 0, duration: 0.12)
        ])
        body.run(flash)
    }

    private func updateHealthBar() {
        let ratio = max(0, health / WallNode.maxHealth)
        let fullW: CGFloat = 40
        let fill = fullW * ratio
        healthBarFill.xScale = fill / fullW
        healthBarFill.fillColor = ratio > 0.5
            ? UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
            : ratio > 0.25
            ? UIColor(red: 1.0, green: 0.7, blue: 0.0, alpha: 1)
            : UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
    }
}
