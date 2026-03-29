import SpriteKit

/// Overlay HUD shown during gameplay: wave, metal, base health bar, player health bar.
class HUDNode: SKNode {

    private let waveLabel   = SKLabelNode()
    private let metalLabel  = SKLabelNode()
    private let scoreLabel  = SKLabelNode()

    // Base health bar
    private let baseBarBG   = SKShapeNode()
    private let baseBarFill = SKShapeNode()
    private let baseBarLabel = SKLabelNode()

    // Player health bar
    private let playerBarBG   = SKShapeNode()
    private let playerBarFill = SKShapeNode()
    private let playerBarLabel = SKLabelNode()

    private let barWidth: CGFloat = 120
    private let barHeight: CGFloat = 12

    private var sceneSize: CGSize

    init(sceneSize: CGSize) {
        self.sceneSize = sceneSize
        super.init()
        zPosition = 100
        buildUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func buildUI() {
        let w = sceneSize.width
        let h = sceneSize.height

        // Background panel at top
        let topPanel = SKShapeNode(rectOf: CGSize(width: w, height: 52))
        topPanel.fillColor = UIColor(white: 0, alpha: 0.55)
        topPanel.strokeColor = .clear
        topPanel.position = CGPoint(x: w / 2, y: h - 26)
        addChild(topPanel)

        // Wave label – top left
        waveLabel.fontName   = "AvenirNext-Bold"
        waveLabel.fontSize   = 16
        waveLabel.fontColor  = UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 1)
        waveLabel.horizontalAlignmentMode = .left
        waveLabel.position   = CGPoint(x: 14, y: h - 38)
        addChild(waveLabel)

        // Score – top center
        scoreLabel.fontName  = "AvenirNext-Bold"
        scoreLabel.fontSize  = 14
        scoreLabel.fontColor = .white
        scoreLabel.horizontalAlignmentMode = .center
        scoreLabel.position  = CGPoint(x: w / 2, y: h - 38)
        addChild(scoreLabel)

        // Metal – top right
        metalLabel.fontName  = "AvenirNext-Bold"
        metalLabel.fontSize  = 16
        metalLabel.fontColor = UIColor(red: 0.7, green: 1, blue: 0.4, alpha: 1)
        metalLabel.horizontalAlignmentMode = .right
        metalLabel.position  = CGPoint(x: w - 14, y: h - 38)
        addChild(metalLabel)

        // Base health bar – bottom left
        buildBar(bg: baseBarBG, fill: baseBarFill, label: baseBarLabel,
                 text: "BASE", color: UIColor(red: 0.2, green: 0.5, blue: 1, alpha: 1),
                 at: CGPoint(x: 14 + barWidth / 2, y: 40))

        // Player health bar – bottom right
        buildBar(bg: playerBarBG, fill: playerBarFill, label: playerBarLabel,
                 text: "YOU", color: UIColor(red: 0.2, green: 0.85, blue: 0.3, alpha: 1),
                 at: CGPoint(x: w - 14 - barWidth / 2, y: 40))
    }

    private func buildBar(bg: SKShapeNode, fill: SKShapeNode, label: SKLabelNode,
                          text: String, color: UIColor, at pos: CGPoint) {
        let barSize = CGSize(width: barWidth, height: barHeight)

        // Configure bg (we'll replace path via copy pattern)
        let bgNode = bg
        bgNode.path = CGPath(roundedRect: CGRect(x: -barWidth/2, y: -barHeight/2,
                                                  width: barWidth, height: barHeight),
                              cornerWidth: 4, cornerHeight: 4, transform: nil)
        bgNode.fillColor = UIColor(white: 0.15, alpha: 0.85)
        bgNode.strokeColor = UIColor(white: 1, alpha: 0.2)
        bgNode.lineWidth = 1
        bgNode.position = pos
        addChild(bgNode)

        fill.path = bgNode.path
        fill.fillColor = color
        fill.strokeColor = .clear
        fill.position = pos
        addChild(fill)

        label.text = text
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 10
        label.fontColor = UIColor(white: 1, alpha: 0.7)
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.position = CGPoint(x: pos.x, y: pos.y - barHeight - 8)
        addChild(label)

        _ = barSize // silence warning
    }

    // MARK: – Updates

    func update(wave: Int, metal: Int, score: Int,
                baseHealth: CGFloat, playerHealth: CGFloat) {
        waveLabel.text  = "WAVE \(wave)"
        metalLabel.text = "⚙ \(metal)"
        scoreLabel.text = "Score: \(score)"

        setBar(fill: baseBarFill, ratio: baseHealth / BaseNode.maxHealth,
               color: UIColor(red: 0.2, green: 0.5, blue: 1, alpha: 1))
        setBar(fill: playerBarFill, ratio: playerHealth / PlayerNode.maxHealth,
               color: UIColor(red: 0.2, green: 0.85, blue: 0.3, alpha: 1))
    }

    private func setBar(fill: SKShapeNode, ratio: CGFloat, color: UIColor) {
        let r = max(0, min(1, ratio))
        fill.xScale = r
        // Shift so it shrinks from the right
        let origin = fill.position.x
        fill.position.x = origin
        fill.fillColor = r > 0.5 ? color
            : r > 0.25 ? UIColor(red: 1, green: 0.7, blue: 0, alpha: 1)
            : UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
    }

    func showWaveAnnouncement(wave: Int) {
        let bg = SKShapeNode(rectOf: CGSize(width: 260, height: 60), cornerRadius: 10)
        bg.fillColor = UIColor(white: 0, alpha: 0.75)
        bg.strokeColor = UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1)
        bg.lineWidth = 2
        bg.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        bg.zPosition = 150
        addChild(bg)

        let lbl = SKLabelNode(text: "WAVE \(wave)")
        lbl.fontName = "AvenirNext-Heavy"
        lbl.fontSize = 32
        lbl.fontColor = UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1)
        lbl.verticalAlignmentMode = .center
        bg.addChild(lbl)

        bg.run(.sequence([
            .wait(forDuration: 1.5),
            .fadeOut(withDuration: 0.4),
            .removeFromParent()
        ]))
    }
}
