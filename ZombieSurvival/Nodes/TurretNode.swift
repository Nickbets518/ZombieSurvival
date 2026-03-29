import SpriteKit

class TurretNode: SKNode {

    static let maxHealth: CGFloat = 80
    static let repairCost: Int = 40
    static let buildCost: Int  = 60
    static let range: CGFloat  = 200

    private let base: SKShapeNode
    private let barrel: SKShapeNode
    private let healthBarBG: SKShapeNode
    private(set) var healthBarFill: SKShapeNode

    var health: CGFloat = maxHealth { didSet { updateHealthBar() } }
    var isDestroyed: Bool { health <= 0 }
    var fireCooldown: TimeInterval = 1.2
    var lastFireTime: TimeInterval = 0
    var bulletDamage: CGFloat = 20

    override init() {
        base = SKShapeNode(circleOfRadius: 14)
        base.fillColor = UIColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1)
        base.strokeColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        base.lineWidth = 2

        barrel = SKShapeNode(rectOf: CGSize(width: 6, height: 20), cornerRadius: 2)
        barrel.fillColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1)
        barrel.strokeColor = .clear
        barrel.position = CGPoint(x: 0, y: 14)

        let barW: CGFloat = 28
        healthBarBG = SKShapeNode(rectOf: CGSize(width: barW, height: 5), cornerRadius: 2)
        healthBarBG.fillColor = UIColor(white: 0.2, alpha: 0.8)
        healthBarBG.strokeColor = .clear
        healthBarBG.position = CGPoint(x: 0, y: 22)

        healthBarFill = SKShapeNode(rectOf: CGSize(width: barW, height: 5), cornerRadius: 2)
        healthBarFill.fillColor = UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
        healthBarFill.strokeColor = .clear
        healthBarFill.position = CGPoint(x: 0, y: 22)

        super.init()
        addChild(base)
        addChild(barrel)
        addChild(healthBarBG)
        addChild(healthBarFill)
    }

    required init?(coder: NSCoder) { fatalError() }

    func takeDamage(_ amount: CGFloat) {
        guard !isDestroyed else { return }
        health = max(0, health - amount)
        if isDestroyed { showDestroyed() }
    }

    func repair(to amount: CGFloat = maxHealth) {
        health = min(maxHealth, amount)
        base.alpha = 1.0
        barrel.alpha = 1.0
    }

    func aimAt(position target: CGPoint) {
        let dx = target.x - self.position.x
        let dy = target.y - self.position.y
        let angle = atan2(dy, dx) - .pi / 2
        zRotation = angle
    }

    func canFire(at currentTime: TimeInterval) -> Bool {
        !isDestroyed && currentTime - lastFireTime >= fireCooldown
    }

    func didFire(at time: TimeInterval) {
        lastFireTime = time
    }

    private func showDestroyed() {
        base.alpha = 0.4
        barrel.alpha = 0.3
    }

    private func updateHealthBar() {
        let ratio = max(0, health / TurretNode.maxHealth)
        healthBarFill.xScale = ratio
        healthBarFill.fillColor = ratio > 0.5
            ? UIColor(red: 0.2, green: 0.9, blue: 0.2, alpha: 1)
            : ratio > 0.25
            ? UIColor(red: 1.0, green: 0.7, blue: 0.0, alpha: 1)
            : UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
    }
}
