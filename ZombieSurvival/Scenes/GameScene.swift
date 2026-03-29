import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: – Layout constants
    private let baseCenter: CGPoint
    private let wallOffset: CGFloat = 110

    // MARK: – Game objects  (internal so GameScene+Restore.swift can access them)
    var baseNode: BaseNode!
    var walls: [WallNode.WallSide: WallNode] = [:]
    var turrets: [TurretNode] = []
    var player: PlayerNode!
    private var zombies: [ZombieNode] = []
    private var hud: HUDNode!

    // MARK: – Managers
    private var waveManager: WaveManager!

    // MARK: – Touch & movement
    private var touchTarget: CGPoint?
    private var lastUpdateTime: TimeInterval = 0

    // MARK: – Phase flags
    private var waveActive = false
    private var transitioningToRepair = false

    override init(size: CGSize) {
        baseCenter = CGPoint(x: size.width / 2, y: size.height / 2)
        super.init(size: size)
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: – Scene lifecycle

    override func didMove(to view: SKView) {
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self
        physicsWorld.speed = 1

        buildBackground()
        buildBase()
        buildWalls()
        buildTurrets()
        buildPlayer()
        buildHUD()
        setupWave()
    }

    // MARK: – Scene construction

    private func buildBackground() {
        backgroundColor = UIColor(red: 0.07, green: 0.12, blue: 0.07, alpha: 1)

        // Grid
        let gridColor = UIColor(white: 1, alpha: 0.035)
        for x in stride(from: 0, through: Int(size.width), by: 40) {
            let ln = SKShapeNode(); let p = CGMutablePath()
            p.move(to: CGPoint(x: x, y: 0))
            p.addLine(to: CGPoint(x: x, y: Int(size.height)))
            ln.path = p; ln.strokeColor = gridColor; addChild(ln)
        }
        for y in stride(from: 0, through: Int(size.height), by: 40) {
            let ln = SKShapeNode(); let p = CGMutablePath()
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: Int(size.width), y: y))
            ln.path = p; ln.strokeColor = gridColor; addChild(ln)
        }
    }

    private func buildBase() {
        baseNode = BaseNode()
        baseNode.position = baseCenter
        addChild(baseNode)
    }

    private func buildWalls() {
        let positions: [WallNode.WallSide: CGPoint] = [
            .top:    CGPoint(x: baseCenter.x, y: baseCenter.y + wallOffset),
            .bottom: CGPoint(x: baseCenter.x, y: baseCenter.y - wallOffset),
            .left:   CGPoint(x: baseCenter.x - wallOffset, y: baseCenter.y),
            .right:  CGPoint(x: baseCenter.x + wallOffset, y: baseCenter.y)
        ]
        for (side, pos) in positions {
            let w = WallNode(side: side)
            w.position = pos
            addChild(w)
            walls[side] = w
        }
    }

    private func buildTurrets() {
        let corners: [CGPoint] = [
            CGPoint(x: baseCenter.x - wallOffset, y: baseCenter.y + wallOffset),
            CGPoint(x: baseCenter.x + wallOffset, y: baseCenter.y + wallOffset),
            CGPoint(x: baseCenter.x - wallOffset, y: baseCenter.y - wallOffset),
            CGPoint(x: baseCenter.x + wallOffset, y: baseCenter.y - wallOffset)
        ]
        for pos in corners {
            let t = TurretNode()
            t.position = pos
            addChild(t)
            turrets.append(t)
        }
    }

    private func buildPlayer() {
        player = PlayerNode()
        player.position = CGPoint(x: baseCenter.x, y: baseCenter.y - 30)
        addChild(player)
    }

    private func buildHUD() {
        hud = HUDNode(sceneSize: size)
        addChild(hud)
        refreshHUD()
    }

    private func setupWave() {
        let gs = GameState.shared
        waveManager = WaveManager(startingWave: gs.wave)
        waveManager.onSpawnZombie = { [weak self] type, pos in
            self?.spawnZombie(type: type, at: pos)
        }
        waveManager.onWaveComplete = { [weak self] in
            self?.onWaveComplete()
        }
        waveManager.start()
        waveActive = true
        hud.showWaveAnnouncement(wave: gs.wave)
    }

    // MARK: – Spawn

    private func spawnZombie(type: ZombieType, at pos: CGPoint) {
        let z = ZombieNode(type: type)
        z.position = pos
        addChild(z)
        zombies.append(z)
    }

    // MARK: – Main update loop

    override func update(_ currentTime: TimeInterval) {
        let dt: CGFloat = lastUpdateTime == 0 ? 0.016
            : CGFloat(min(currentTime - lastUpdateTime, 0.05))
        lastUpdateTime = currentTime

        guard waveActive else { return }

        waveManager.update(deltaTime: Double(dt), sceneSize: size)
        updatePlayer(dt: dt, currentTime: currentTime)
        updateZombies(dt: dt, currentTime: currentTime)
        updateTurrets(currentTime: currentTime)
        refreshHUD()

        if player.isDead || baseNode.isDestroyed {
            triggerGameOver()
        }
    }

    // MARK: – Player update

    private func updatePlayer(dt: CGFloat, currentTime: TimeInterval) {
        if let target = touchTarget {
            player.move(toward: target, deltaTime: dt)
            if hypot(target.x - player.position.x, target.y - player.position.y) < 6 {
                touchTarget = nil
            }
        }
    }

    // MARK: – Zombie AI

    private func updateZombies(dt: CGFloat, currentTime: TimeInterval) {
        for zombie in zombies where !zombie.isDead {
            let target = nearestTarget(for: zombie)
            guard let target else { continue }

            let dist = distance(zombie.position, target.position)
            let attackDist: CGFloat = zombie.zombieType.size.width / 2 + 24

            if dist < attackDist {
                if zombie.canAttack(at: currentTime) {
                    zombie.didAttack(at: currentTime)
                    attackTarget(target, with: zombie)
                }
            } else {
                zombie.moveToward(point: target.position, deltaTime: dt)
            }
        }
    }

    private func nearestTarget(for zombie: ZombieNode) -> SKNode? {
        var candidates: [SKNode] = []
        // Alive walls
        for w in walls.values where !w.isDestroyed { candidates.append(w) }
        // Base
        candidates.append(baseNode)
        // Player
        if !player.isDead { candidates.append(player) }

        return candidates.min { distance(zombie.position, $0.position) < distance(zombie.position, $1.position) }
    }

    private func attackTarget(_ target: SKNode, with zombie: ZombieNode) {
        if let wall = target as? WallNode {
            wall.takeDamage(zombie.zombieType.damage)
        } else if let base = target as? BaseNode {
            base.takeDamage(zombie.zombieType.damage)
        } else if target is PlayerNode {
            player.takeDamage(zombie.zombieType.damage)
        }

        // Exploder explodes on contact
        if zombie.zombieType == .exploder {
            explode(zombie)
        }
    }

    private func explode(_ zombie: ZombieNode) {
        let blast = SKShapeNode(circleOfRadius: 60)
        blast.fillColor = UIColor(red: 1, green: 0.5, blue: 0, alpha: 0.4)
        blast.strokeColor = .clear
        blast.position = zombie.position
        blast.zPosition = 5
        addChild(blast)
        blast.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()]))

        // Damage nearby walls and base
        for wall in walls.values {
            if distance(zombie.position, wall.position) < 70 {
                wall.takeDamage(zombie.zombieType.damage)
            }
        }
        if distance(zombie.position, baseNode.position) < 80 {
            baseNode.takeDamage(zombie.zombieType.damage)
        }
        if distance(zombie.position, player.position) < 70 {
            player.takeDamage(zombie.zombieType.damage * 0.5)
        }
        killZombie(zombie)
    }

    // MARK: – Turret AI

    private func updateTurrets(currentTime: TimeInterval) {
        for turret in turrets where !turret.isDestroyed {
            guard let target = nearestZombie(from: turret.position, range: TurretNode.range) else { continue }
            turret.aimAt(position: target.position)
            if turret.canFire(at: currentTime) {
                turret.didFire(at: currentTime)
                fireBullet(from: turret.position, toward: target.position,
                           damage: turret.bulletDamage)
            }
        }
    }

    private func nearestZombie(from point: CGPoint, range: CGFloat) -> ZombieNode? {
        zombies.filter { !$0.isDead && distance(point, $0.position) <= range }
               .min { distance(point, $0.position) < distance(point, $1.position) }
    }

    private func fireBullet(from origin: CGPoint, toward target: CGPoint, damage: CGFloat) {
        let dx = target.x - origin.x
        let dy = target.y - origin.y
        let len = sqrt(dx * dx + dy * dy)
        let speed: CGFloat = 380
        let vel = CGVector(dx: dx / len * speed, dy: dy / len * speed)

        let bullet = BulletNode(damage: damage, velocity: vel)
        bullet.position = origin
        addChild(bullet)
    }

    // MARK: – Physics contacts

    func didBegin(_ contact: SKPhysicsContact) {
        let a = contact.bodyA.node
        let b = contact.bodyB.node

        let bullet = [a, b].first(where: { $0 is BulletNode }) as? BulletNode
        let zombie = [a, b].first(where: { $0 is ZombieNode }) as? ZombieNode

        if let bullet, let zombie {
            bullet.removeFromParent()
            zombie.takeDamage(bullet.damage)
            if zombie.isDead { killZombie(zombie) }
        }
    }

    private func killZombie(_ zombie: ZombieNode) {
        guard !zombie.isDead || zombie.health > 0 else { return }
        // Force mark dead
        zombie.takeDamage(9999)

        let gs = GameState.shared
        gs.earnMetal(zombie.zombieType.metalDrop)
        gs.addScore(zombie.zombieType.scoreDrop)

        zombie.die { [weak self] in
            self?.zombies.removeAll { $0 === zombie }
            self?.waveManager.zombieKilled()
        }

        spawnMetalPickup(at: zombie.position, amount: zombie.zombieType.metalDrop)
    }

    private func spawnMetalPickup(at pos: CGPoint, amount: Int) {
        let icon = SKLabelNode(text: "+\(amount)⚙")
        icon.fontName = "AvenirNext-Bold"
        icon.fontSize = 14
        icon.fontColor = UIColor(red: 0.7, green: 1, blue: 0.4, alpha: 1)
        icon.position = pos
        icon.zPosition = 10
        addChild(icon)
        icon.run(.sequence([
            .group([
                .moveBy(x: 0, y: 30, duration: 0.8),
                .fadeOut(withDuration: 0.8)
            ]),
            .removeFromParent()
        ]))
    }

    // MARK: – Player attack (tap on zombie)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let pos = touch.location(in: self)

        // If tapped on a zombie → attack
        if let tappedZombie = nodes(at: pos).first(where: { $0 is ZombieNode }) as? ZombieNode,
           !tappedZombie.isDead,
           player.canAttack(at: lastUpdateTime),
           distance(player.position, tappedZombie.position) <= PlayerNode.attackRange * 2.5 {
            lastUpdateTime = lastUpdateTime  // no-op to suppress warning
            player.attackAnimation()
            tappedZombie.takeDamage(PlayerNode.attackDamage)
            if tappedZombie.isDead { killZombie(tappedZombie) }
        } else {
            // Move player
            touchTarget = pos
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        touchTarget = touch.location(in: self)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchTarget = nil
    }

    // MARK: – Wave complete

    private func onWaveComplete() {
        guard !transitioningToRepair else { return }
        transitioningToRepair = true
        waveActive = false

        // Show a brief "Wave Clear!" message before transitioning
        let banner = SKShapeNode(rectOf: CGSize(width: 280, height: 64), cornerRadius: 12)
        banner.fillColor = UIColor(white: 0, alpha: 0.8)
        banner.strokeColor = UIColor(red: 0.4, green: 0.9, blue: 0.4, alpha: 1)
        banner.lineWidth = 2
        banner.position = CGPoint(x: size.width / 2, y: size.height / 2)
        banner.zPosition = 200
        addChild(banner)

        let lbl = SKLabelNode(text: "WAVE CLEAR!")
        lbl.fontName = "AvenirNext-Heavy"
        lbl.fontSize = 28
        lbl.fontColor = UIColor(red: 0.4, green: 0.9, blue: 0.4, alpha: 1)
        lbl.verticalAlignmentMode = .center
        banner.addChild(lbl)

        banner.run(.sequence([.wait(forDuration: 1.5), .fadeOut(withDuration: 0.5), .removeFromParent()])) { [weak self] in
            self?.goToRepair()
        }
    }

    private func goToRepair() {
        let snapshot = WallSnapshot(
            topHealth:    walls[.top]?.health    ?? 0,
            bottomHealth: walls[.bottom]?.health ?? 0,
            leftHealth:   walls[.left]?.health   ?? 0,
            rightHealth:  walls[.right]?.health  ?? 0,
            baseHealth:   baseNode.health,
            playerHealth: player.health
        )
        let scene = RepairScene(size: size, snapshot: snapshot)
        scene.scaleMode = .resizeFill
        view?.presentScene(scene, transition: .fade(with: .black, duration: 0.4))
    }

    // MARK: – Game over

    private func triggerGameOver() {
        guard waveActive else { return }
        waveActive = false
        let gs = GameState.shared
        if gs.score > gs.highScore { gs.highScore = gs.score }

        let scene = GameOverScene(size: size)
        scene.scaleMode = .resizeFill
        run(.wait(forDuration: 1.0)) { [weak self] in
            self?.view?.presentScene(scene, transition: .fade(with: .black, duration: 0.5))
        }
    }

    // MARK: – HUD

    private func refreshHUD() {
        let gs = GameState.shared
        hud.update(
            wave:         gs.wave,
            metal:        gs.metal,
            score:        gs.score,
            baseHealth:   baseNode.health,
            playerHealth: player.health
        )
    }

    // MARK: – Utility

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = a.x - b.x; let dy = a.y - b.y
        return sqrt(dx * dx + dy * dy)
    }
}

// MARK: – Helpers

/// Lightweight struct passed from GameScene → RepairScene so we can restore wall health.
struct WallSnapshot {
    var topHealth:    CGFloat
    var bottomHealth: CGFloat
    var leftHealth:   CGFloat
    var rightHealth:  CGFloat
    var baseHealth:   CGFloat
    var playerHealth: CGFloat
}
