import SpriteKit

/// The between-waves repair & build panel shown in RepairScene.
class BuildMenuNode: SKNode {

    struct ButtonTag {
        static let repairTop    = "repairTop"
        static let repairBottom = "repairBottom"
        static let repairLeft   = "repairLeft"
        static let repairRight  = "repairRight"
        static let repairAll    = "repairAll"
        static let adMetal      = "adMetal"
        static let adFullRepair = "adFullRepair"
        static let startWave    = "startWave"
    }

    var onButton: ((String) -> Void)?

    private let sceneSize: CGSize
    private var timerLabel: SKLabelNode!
    private var metalLabel: SKLabelNode!
    var countdownTimer: Int = 30

    init(sceneSize: CGSize) {
        self.sceneSize = sceneSize
        super.init()
        zPosition = 50
        buildUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func buildUI() {
        let w = sceneSize.width
        let h = sceneSize.height

        // Dimmed backdrop
        let dim = SKShapeNode(rectOf: sceneSize)
        dim.fillColor = UIColor(white: 0, alpha: 0.7)
        dim.strokeColor = .clear
        dim.position = CGPoint(x: w / 2, y: h / 2)
        addChild(dim)

        // Title
        let title = label("REPAIR BASE", size: 26, color: UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 1))
        title.position = CGPoint(x: w / 2, y: h - 80)
        addChild(title)

        // Metal count
        metalLabel = label("⚙ Metal: 0", size: 18, color: UIColor(red: 0.6, green: 1, blue: 0.4, alpha: 1))
        metalLabel.position = CGPoint(x: w / 2, y: h - 115)
        addChild(metalLabel)

        // Wall repair buttons
        let wallButtons: [(tag: String, title: String)] = [
            (.repairTop,    "Repair TOP Wall  (20⚙)"),
            (.repairBottom, "Repair BOTTOM Wall  (20⚙)"),
            (.repairLeft,   "Repair LEFT Wall  (20⚙)"),
            (.repairRight,  "Repair RIGHT Wall  (20⚙)")
        ]
        for (i, b) in wallButtons.enumerated() {
            let btn = makeButton(title: b.title, tag: b.tag,
                                 color: UIColor(red: 0.25, green: 0.45, blue: 0.25, alpha: 1))
            btn.position = CGPoint(x: w / 2, y: h - 165 - CGFloat(i) * 52)
            addChild(btn)
        }

        // Repair all
        let repAll = makeButton(title: "Repair ALL  (60⚙)",
                                tag: ButtonTag.repairAll,
                                color: UIColor(red: 0.4, green: 0.2, blue: 0.0, alpha: 1))
        repAll.position = CGPoint(x: w / 2, y: h - 165 - 4 * 52)
        addChild(repAll)

        // Ad buttons
        let adMetal = makeButton(title: "Watch Ad → +30 ⚙",
                                 tag: ButtonTag.adMetal,
                                 color: UIColor(red: 0.15, green: 0.15, blue: 0.45, alpha: 1))
        adMetal.position = CGPoint(x: w / 2, y: h - 165 - 5 * 52)
        addChild(adMetal)

        let adFull = makeButton(title: "Watch Ad → Full Repair",
                                tag: ButtonTag.adFullRepair,
                                color: UIColor(red: 0.15, green: 0.15, blue: 0.45, alpha: 1))
        adFull.position = CGPoint(x: w / 2, y: h - 165 - 6 * 52)
        addChild(adFull)

        // Timer + start button at bottom
        timerLabel = label("Next wave in: 30s", size: 14, color: UIColor(white: 0.7, alpha: 1))
        timerLabel.position = CGPoint(x: w / 2, y: 90)
        addChild(timerLabel)

        let startBtn = makeButton(title: "START WAVE NOW",
                                  tag: ButtonTag.startWave,
                                  color: UIColor(red: 0.7, green: 0.1, blue: 0.1, alpha: 1))
        startBtn.position = CGPoint(x: w / 2, y: 44)
        addChild(startBtn)
    }

    // MARK: – Helpers

    private func label(_ text: String, size: CGFloat, color: UIColor) -> SKLabelNode {
        let l = SKLabelNode(text: text)
        l.fontName = "AvenirNext-Bold"
        l.fontSize = size
        l.fontColor = color
        l.verticalAlignmentMode = .center
        l.horizontalAlignmentMode = .center
        return l
    }

    private func makeButton(title: String, tag: String, color: UIColor) -> SKNode {
        let container = SKNode()
        container.name = tag

        let bg = SKShapeNode(rectOf: CGSize(width: 280, height: 44), cornerRadius: 8)
        bg.fillColor = color
        bg.strokeColor = UIColor(white: 1, alpha: 0.25)
        bg.lineWidth = 1
        bg.name = tag
        container.addChild(bg)

        let lbl = SKLabelNode(text: title)
        lbl.fontName  = "AvenirNext-Bold"
        lbl.fontSize  = 14
        lbl.fontColor = .white
        lbl.verticalAlignmentMode = .center
        lbl.name = tag
        bg.addChild(lbl)
        return container
    }

    // MARK: – Public updates

    func updateMetal(_ metal: Int) {
        metalLabel.text = "⚙ Metal: \(metal)"
    }

    func updateTimer(_ seconds: Int) {
        countdownTimer = seconds
        timerLabel.text = "Next wave in: \(seconds)s"
    }
}
