import SpriteKit
import GoogleMobileAds

/// Between-wave scene: player can spend metal to repair walls, watch ads, then start the next wave.
class RepairScene: SKScene {

    private let snapshot: WallSnapshot
    private var menu: BuildMenuNode!
    private var countdown = 30
    private weak var viewController: UIViewController?
    private var bannerView: BannerView?
    private var timerAction: SKAction?

    // Local mutable health copies
    private var topHealth:    CGFloat
    private var bottomHealth: CGFloat
    private var leftHealth:   CGFloat
    private var rightHealth:  CGFloat

    init(size: CGSize, snapshot: WallSnapshot) {
        self.snapshot     = snapshot
        self.topHealth    = snapshot.topHealth
        self.bottomHealth = snapshot.bottomHealth
        self.leftHealth   = snapshot.leftHealth
        self.rightHealth  = snapshot.rightHealth
        super.init(size: size)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        viewController = view.window?.rootViewController
        backgroundColor = UIColor(red: 0.05, green: 0.07, blue: 0.05, alpha: 1)

        let gs = GameState.shared

        menu = BuildMenuNode(sceneSize: size)
        menu.onButton = { [weak self] tag in self?.handleButton(tag) }
        menu.updateMetal(gs.metal)
        addChild(menu)

        // Show banner ad
        if let vc = viewController {
            let banner = AdManager.shared.createBanner(in: vc)
            banner.translatesAutoresizingMaskIntoConstraints = false
            vc.view.addSubview(banner)
            NSLayoutConstraint.activate([
                banner.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
                banner.topAnchor.constraint(equalTo: vc.view.safeAreaLayoutGuide.topAnchor)
            ])
            bannerView = banner
        }

        // Pre-load rewarded ad
        AdManager.shared.loadRewarded()

        startCountdown()

        // Show interstitial every 3rd wave
        let wave = gs.wave
        if wave % 3 == 0, let vc = viewController {
            run(.wait(forDuration: 0.3)) {
                AdManager.shared.loadInterstitial(from: vc)
                AdManager.shared.showInterstitialIfReady(from: vc)
            }
        }
    }

    override func willMove(from view: SKView) {
        bannerView?.removeFromSuperview()
        bannerView = nil
    }

    // MARK: – Countdown timer

    private func startCountdown() {
        countdown = 30
        menu.updateTimer(countdown)
        let tick = SKAction.sequence([
            .wait(forDuration: 1.0),
            .run { [weak self] in
                guard let self else { return }
                self.countdown -= 1
                self.menu.updateTimer(self.countdown)
                if self.countdown <= 0 { self.startNextWave() }
            }
        ])
        run(.repeatForever(tick), withKey: "countdown")
    }

    // MARK: – Button handling

    private func handleButton(_ tag: String) {
        let gs = GameState.shared
        switch tag {
        case BuildMenuNode.ButtonTag.repairTop:
            repairWall(health: &topHealth, cost: WallNode.repairCost)

        case BuildMenuNode.ButtonTag.repairBottom:
            repairWall(health: &bottomHealth, cost: WallNode.repairCost)

        case BuildMenuNode.ButtonTag.repairLeft:
            repairWall(health: &leftHealth, cost: WallNode.repairCost)

        case BuildMenuNode.ButtonTag.repairRight:
            repairWall(health: &rightHealth, cost: WallNode.repairCost)

        case BuildMenuNode.ButtonTag.repairAll:
            let cost = WallNode.repairCost * 3
            if gs.spendMetal(cost) {
                topHealth    = WallNode.maxHealth
                bottomHealth = WallNode.maxHealth
                leftHealth   = WallNode.maxHealth
                rightHealth  = WallNode.maxHealth
                flashSuccess()
            } else {
                flashNotEnoughMetal()
            }
            menu.updateMetal(gs.metal)

        case BuildMenuNode.ButtonTag.adMetal:
            watchAdForMetal()

        case BuildMenuNode.ButtonTag.adFullRepair:
            watchAdForFullRepair()

        case BuildMenuNode.ButtonTag.startWave:
            startNextWave()

        default:
            break
        }
    }

    private func repairWall(health: inout CGFloat, cost: Int) {
        let gs = GameState.shared
        guard health < WallNode.maxHealth else { return }
        if gs.spendMetal(cost) {
            health = WallNode.maxHealth
            flashSuccess()
        } else {
            flashNotEnoughMetal()
        }
        menu.updateMetal(gs.metal)
    }

    // MARK: – Ad rewards

    private func watchAdForMetal() {
        guard let vc = viewController else { return }
        if AdManager.shared.isRewardedReady {
            AdManager.shared.showRewarded(from: vc) { [weak self] amount in
                GameState.shared.earnMetal(amount)
                self?.menu.updateMetal(GameState.shared.metal)
                self?.flashSuccess()
            }
        } else {
            showToast("Ad not ready, please wait…")
            AdManager.shared.loadRewarded()
        }
    }

    private func watchAdForFullRepair() {
        guard let vc = viewController else { return }
        if AdManager.shared.isRewardedReady {
            AdManager.shared.showRewarded(from: vc) { [weak self] _ in
                guard let self else { return }
                self.topHealth    = WallNode.maxHealth
                self.bottomHealth = WallNode.maxHealth
                self.leftHealth   = WallNode.maxHealth
                self.rightHealth  = WallNode.maxHealth
                self.flashSuccess()
                self.showToast("Base fully repaired!")
            }
        } else {
            showToast("Ad not ready, please wait…")
            AdManager.shared.loadRewarded()
        }
    }

    // MARK: – Wave transition

    private func startNextWave() {
        removeAction(forKey: "countdown")
        GameState.shared.wave += 1

        let newSnapshot = WallSnapshot(
            topHealth:    topHealth,
            bottomHealth: bottomHealth,
            leftHealth:   leftHealth,
            rightHealth:  rightHealth,
            baseHealth:   snapshot.baseHealth,
            playerHealth: snapshot.playerHealth
        )
        let scene = GameSceneFromRepair(size: size, wallSnapshot: newSnapshot)
        scene.scaleMode = .resizeFill
        view?.presentScene(scene, transition: .fade(with: .black, duration: 0.4))
    }

    // MARK: – UI feedback

    private func flashSuccess() {
        let flash = SKShapeNode(rectOf: size)
        flash.fillColor = UIColor(red: 0.2, green: 1, blue: 0.4, alpha: 0.15)
        flash.strokeColor = .clear
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.zPosition = 200
        addChild(flash)
        flash.run(.sequence([.fadeOut(withDuration: 0.35), .removeFromParent()]))
    }

    private func flashNotEnoughMetal() {
        showToast("Not enough metal!")
    }

    private func showToast(_ text: String) {
        let bg = SKShapeNode(rectOf: CGSize(width: 240, height: 40), cornerRadius: 8)
        bg.fillColor = UIColor(white: 0.1, alpha: 0.9)
        bg.strokeColor = UIColor(white: 0.4, alpha: 0.5)
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2 - 100)
        bg.zPosition = 250
        addChild(bg)

        let lbl = SKLabelNode(text: text)
        lbl.fontName = "AvenirNext-Bold"
        lbl.fontSize = 14
        lbl.fontColor = UIColor(red: 1, green: 0.4, blue: 0.4, alpha: 1)
        lbl.verticalAlignmentMode = .center
        bg.addChild(lbl)

        bg.run(.sequence([.wait(forDuration: 1.5), .fadeOut(withDuration: 0.3), .removeFromParent()]))
    }

    // MARK: – Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let pos = touch.location(in: self)
        let tapped = nodes(at: pos)
        if let name = tapped.first(where: { $0.name != nil })?.name {
            menu.onButton?(name)
        }
    }
}

// MARK: – GameScene variant that restores wall health from repair snapshot

class GameSceneFromRepair: GameScene {
    let wallSnapshot: WallSnapshot

    init(size: CGSize, wallSnapshot: WallSnapshot) {
        self.wallSnapshot = wallSnapshot
        super.init(size: size)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        // Restore wall health from repair phase choices
        applySnapshot()
    }

    private func applySnapshot() {
        // Access walls via mirror — walls are private in GameScene.
        // We expose a dedicated restoration method instead (see GameScene extension below).
        restoreWalls(from: wallSnapshot)
    }
}
