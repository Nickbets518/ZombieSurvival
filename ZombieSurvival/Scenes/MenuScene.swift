import SpriteKit
import GoogleMobileAds

class MenuScene: SKScene {

    private var bannerView: BannerView?
    private weak var viewController: UIViewController?

    override func didMove(to view: SKView) {
        viewController = view.window?.rootViewController

        buildBackground()
        buildUI()
        AdManager.shared.loadRewarded()

        // Show banner
        if let vc = viewController {
            let banner = AdManager.shared.createBanner(in: vc)
            banner.translatesAutoresizingMaskIntoConstraints = false
            vc.view.addSubview(banner)
            NSLayoutConstraint.activate([
                banner.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
                banner.bottomAnchor.constraint(equalTo: vc.view.safeAreaLayoutGuide.bottomAnchor)
            ])
            bannerView = banner
        }
    }

    private func buildBackground() {
        backgroundColor = UIColor(red: 0.08, green: 0.1, blue: 0.08, alpha: 1)

        // Subtle grid
        for x in stride(from: 0, through: Int(size.width), by: 40) {
            let line = SKShapeNode()
            let path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: Int(size.height)))
            line.path = path
            line.strokeColor = UIColor(white: 1, alpha: 0.03)
            addChild(line)
        }
        for y in stride(from: 0, through: Int(size.height), by: 40) {
            let line = SKShapeNode()
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: Int(size.width), y: y))
            line.path = path
            line.strokeColor = UIColor(white: 1, alpha: 0.03)
            addChild(line)
        }
    }

    private func buildUI() {
        let cx = size.width / 2
        let cy = size.height / 2

        // Title
        let title = SKLabelNode(text: "ZOMBIE")
        title.fontName = "AvenirNext-Heavy"
        title.fontSize = 52
        title.fontColor = UIColor(red: 1, green: 0.2, blue: 0.2, alpha: 1)
        title.position = CGPoint(x: cx, y: cy + 140)
        addChild(title)

        let sub = SKLabelNode(text: "SURVIVAL")
        sub.fontName = "AvenirNext-Heavy"
        sub.fontSize = 34
        sub.fontColor = UIColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1)
        sub.position = CGPoint(x: cx, y: cy + 95)
        addChild(sub)

        // Tagline
        let tag = SKLabelNode(text: "Build. Defend. Survive.")
        tag.fontName = "AvenirNext-Medium"
        tag.fontSize = 16
        tag.fontColor = UIColor(white: 0.6, alpha: 1)
        tag.position = CGPoint(x: cx, y: cy + 60)
        addChild(tag)

        // High score
        let hs = GameState.shared.highScore
        if hs > 0 {
            let hsLabel = SKLabelNode(text: "Best: \(hs)")
            hsLabel.fontName = "AvenirNext-Bold"
            hsLabel.fontSize = 14
            hsLabel.fontColor = UIColor(red: 0.7, green: 1, blue: 0.4, alpha: 1)
            hsLabel.position = CGPoint(x: cx, y: cy + 35)
            addChild(hsLabel)
        }

        // Play button
        let play = makeButton(text: "PLAY", tag: "play",
                              color: UIColor(red: 0.7, green: 0.1, blue: 0.1, alpha: 1))
        play.position = CGPoint(x: cx, y: cy - 20)
        addChild(play)

        // Instructions
        let instr = SKLabelNode(text: "Drag to move · Tap zombies to shoot")
        instr.fontName = "AvenirNext-Regular"
        instr.fontSize = 12
        instr.fontColor = UIColor(white: 0.5, alpha: 1)
        instr.position = CGPoint(x: cx, y: cy - 80)
        addChild(instr)

        // Zombie decorations
        spawnDecoZombies()
    }

    private func makeButton(text: String, tag: String, color: UIColor) -> SKNode {
        let node = SKNode()
        node.name = tag
        let bg = SKShapeNode(rectOf: CGSize(width: 220, height: 58), cornerRadius: 12)
        bg.fillColor = color
        bg.strokeColor = UIColor(white: 1, alpha: 0.3)
        bg.lineWidth = 2
        bg.name = tag
        node.addChild(bg)
        let lbl = SKLabelNode(text: text)
        lbl.fontName = "AvenirNext-Heavy"
        lbl.fontSize = 24
        lbl.fontColor = .white
        lbl.verticalAlignmentMode = .center
        lbl.name = tag
        bg.addChild(lbl)
        return node
    }

    private func spawnDecoZombies() {
        for _ in 0..<8 {
            let z = SKShapeNode(rectOf: CGSize(width: 22, height: 22), cornerRadius: 5)
            z.fillColor = UIColor(red: 0.7, green: 0.2, blue: 0.2, alpha: 0.4)
            z.strokeColor = .clear
            z.position = CGPoint(x: CGFloat.random(in: 20...(size.width - 20)),
                                 y: CGFloat.random(in: 20...(size.height - 20)))
            z.zPosition = -1
            addChild(z)
            z.run(.repeatForever(.sequence([
                .moveBy(x: CGFloat.random(in: -30...30),
                        y: CGFloat.random(in: -30...30), duration: 2.0),
                .wait(forDuration: 0.5)
            ])))
        }
    }

    override func willMove(from view: SKView) {
        bannerView?.removeFromSuperview()
        bannerView = nil
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let pos = touch.location(in: self)
        let nodes = nodes(at: pos)
        if nodes.contains(where: { $0.name == "play" }) {
            startGame()
        }
    }

    private func startGame() {
        GameState.shared.reset()
        let scene = GameScene(size: size)
        scene.scaleMode = .resizeFill
        view?.presentScene(scene, transition: .fade(with: .black, duration: 0.5))
    }
}
