import SpriteKit
import GoogleMobileAds

class GameOverScene: SKScene {

    private var bannerView: BannerView?
    private weak var viewController: UIViewController?

    override func didMove(to view: SKView) {
        viewController = view.window?.rootViewController
        backgroundColor = UIColor(red: 0.05, green: 0.03, blue: 0.03, alpha: 1)

        buildUI()

        // Show banner ad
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

        // Show interstitial on game over
        if let vc = viewController {
            run(.wait(forDuration: 0.5)) {
                AdManager.shared.loadInterstitial(from: vc)
                AdManager.shared.showInterstitialIfReady(from: vc)
            }
        }
    }

    override func willMove(from view: SKView) {
        bannerView?.removeFromSuperview()
        bannerView = nil
    }

    private func buildUI() {
        let cx = size.width / 2
        let cy = size.height / 2
        let gs = GameState.shared

        // Blood-red overlay particles (simple shapes)
        for _ in 0..<12 {
            let splat = SKShapeNode(circleOfRadius: CGFloat.random(in: 8...25))
            splat.fillColor = UIColor(red: 0.5, green: 0, blue: 0, alpha: CGFloat.random(in: 0.2...0.4))
            splat.strokeColor = .clear
            splat.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                     y: CGFloat.random(in: 0...size.height))
            splat.zPosition = -1
            addChild(splat)
        }

        // Title
        let gameOver = SKLabelNode(text: "GAME OVER")
        gameOver.fontName = "AvenirNext-Heavy"
        gameOver.fontSize = 46
        gameOver.fontColor = UIColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 1)
        gameOver.position = CGPoint(x: cx, y: cy + 140)
        addChild(gameOver)

        // Wave survived
        let waveLbl = SKLabelNode(text: "Survived \(gs.wave - 1) wave\(gs.wave > 2 ? "s" : "")")
        waveLbl.fontName = "AvenirNext-Bold"
        waveLbl.fontSize = 22
        waveLbl.fontColor = UIColor(white: 0.85, alpha: 1)
        waveLbl.position = CGPoint(x: cx, y: cy + 90)
        addChild(waveLbl)

        // Score
        let scoreLbl = SKLabelNode(text: "Score: \(gs.score)")
        scoreLbl.fontName = "AvenirNext-Bold"
        scoreLbl.fontSize = 26
        scoreLbl.fontColor = UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 1)
        scoreLbl.position = CGPoint(x: cx, y: cy + 50)
        addChild(scoreLbl)

        // High score
        let hsBanner = gs.score >= gs.highScore
            ? "NEW BEST: \(gs.score)!"
            : "Best: \(gs.highScore)"
        let hsLbl = SKLabelNode(text: hsBanner)
        hsLbl.fontName = "AvenirNext-Bold"
        hsLbl.fontSize = gs.score >= gs.highScore ? 18 : 15
        hsLbl.fontColor = UIColor(red: 0.6, green: 1, blue: 0.4, alpha: 1)
        hsLbl.position = CGPoint(x: cx, y: cy + 15)
        addChild(hsLbl)

        // Retry button
        let retry = makeButton(text: "TRY AGAIN", tag: "retry",
                               color: UIColor(red: 0.65, green: 0.1, blue: 0.1, alpha: 1))
        retry.position = CGPoint(x: cx, y: cy - 40)
        addChild(retry)

        // Main menu button
        let menu = makeButton(text: "MAIN MENU", tag: "menu",
                              color: UIColor(red: 0.15, green: 0.15, blue: 0.25, alpha: 1))
        menu.position = CGPoint(x: cx, y: cy - 110)
        addChild(menu)

        // Rewarded "continue" button
        let revive = makeButton(text: "Watch Ad → Revive", tag: "revive",
                                color: UIColor(red: 0.15, green: 0.35, blue: 0.15, alpha: 1))
        revive.position = CGPoint(x: cx, y: cy - 180)
        addChild(revive)
    }

    private func makeButton(text: String, tag: String, color: UIColor) -> SKNode {
        let node = SKNode(); node.name = tag
        let bg = SKShapeNode(rectOf: CGSize(width: 230, height: 52), cornerRadius: 10)
        bg.fillColor = color
        bg.strokeColor = UIColor(white: 1, alpha: 0.25)
        bg.lineWidth = 1.5; bg.name = tag
        node.addChild(bg)
        let lbl = SKLabelNode(text: text)
        lbl.fontName = "AvenirNext-Heavy"; lbl.fontSize = 20
        lbl.fontColor = .white; lbl.verticalAlignmentMode = .center
        lbl.name = tag; bg.addChild(lbl)
        return node
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let pos = touch.location(in: self)
        let name = nodes(at: pos).first(where: { $0.name != nil })?.name

        switch name {
        case "retry":
            GameState.shared.reset()
            let scene = GameScene(size: size)
            scene.scaleMode = .resizeFill
            view?.presentScene(scene, transition: .fade(with: .black, duration: 0.5))

        case "menu":
            let scene = MenuScene(size: size)
            scene.scaleMode = .resizeFill
            view?.presentScene(scene, transition: .fade(with: .black, duration: 0.5))

        case "revive":
            handleRevive()

        default:
            break
        }
    }

    private func handleRevive() {
        guard let vc = viewController else { return }
        if AdManager.shared.isRewardedReady {
            AdManager.shared.showRewarded(from: vc) { [weak self] _ in
                guard let self else { return }
                // Revive: keep wave & score, restore player health
                let scene = GameScene(size: self.size)
                scene.scaleMode = .resizeFill
                self.view?.presentScene(scene, transition: .fade(with: .black, duration: 0.5))
            }
        } else {
            AdManager.shared.loadRewarded()
            // Show toast
            let lbl = SKLabelNode(text: "Ad not ready, try again…")
            lbl.fontName = "AvenirNext-Bold"; lbl.fontSize = 14
            lbl.fontColor = UIColor(red: 1, green: 0.4, blue: 0.4, alpha: 1)
            lbl.position = CGPoint(x: size.width / 2, y: size.height / 2 + 230)
            lbl.zPosition = 300; addChild(lbl)
            lbl.run(.sequence([.wait(forDuration: 2), .fadeOut(withDuration: 0.3), .removeFromParent()]))
        }
    }
}
