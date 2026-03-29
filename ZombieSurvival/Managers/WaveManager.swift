import SpriteKit

/// Responsible for determining how many zombies of which types appear per wave,
/// and spacing out their spawns.
class WaveManager {

    private(set) var wave: Int
    private var spawnQueue: [ZombieType] = []
    private var spawnTimer: TimeInterval = 0
    private var spawnInterval: TimeInterval

    /// Called each time a zombie should be added to the scene.
    var onSpawnZombie: ((ZombieType, CGPoint) -> Void)?

    /// Called once every zombie in the wave has been spawned AND killed.
    var onWaveComplete: (() -> Void)?

    private var totalInWave: Int = 0
    private var spawned: Int = 0
    private var killed: Int = 0

    init(startingWave: Int = 1) {
        self.wave = startingWave
        self.spawnInterval = max(0.4, 1.2 - Double(startingWave) * 0.04)
        buildQueue()
    }

    // MARK: – Public

    func start() {
        spawned = 0
        killed  = 0
        spawnTimer = 0
    }

    func zombieKilled() {
        killed += 1
        if killed >= totalInWave { onWaveComplete?() }
    }

    func update(deltaTime: TimeInterval, sceneSize: CGSize) {
        guard spawned < totalInWave else { return }
        spawnTimer += deltaTime
        if spawnTimer >= spawnInterval {
            spawnTimer = 0
            let type = spawnQueue[spawned]
            let pos  = randomSpawnPoint(sceneSize: sceneSize)
            onSpawnZombie?(type, pos)
            spawned += 1
        }
    }

    func nextWave() {
        wave += 1
        spawnInterval = max(0.3, 1.2 - Double(wave) * 0.04)
        buildQueue()
    }

    // MARK: – Private

    private func buildQueue() {
        let count = zombieCount(forWave: wave)
        totalInWave = count
        spawnQueue = (0..<count).map { _ in ZombieType.random(forWave: wave) }
    }

    private func zombieCount(forWave wave: Int) -> Int {
        return 5 + wave * 3
    }

    private func randomSpawnPoint(sceneSize: CGSize) -> CGPoint {
        let margin: CGFloat = 30
        let side = Int.random(in: 0...3)
        switch side {
        case 0: // top
            return CGPoint(x: CGFloat.random(in: margin...(sceneSize.width - margin)),
                           y: sceneSize.height + margin)
        case 1: // bottom
            return CGPoint(x: CGFloat.random(in: margin...(sceneSize.width - margin)),
                           y: -margin)
        case 2: // left
            return CGPoint(x: -margin,
                           y: CGFloat.random(in: margin...(sceneSize.height - margin)))
        default: // right
            return CGPoint(x: sceneSize.width + margin,
                           y: CGFloat.random(in: margin...(sceneSize.height - margin)))
        }
    }
}
