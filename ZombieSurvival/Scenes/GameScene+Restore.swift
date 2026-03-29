import SpriteKit

extension GameScene {
    /// Restores wall/base/player health to the values chosen during the repair phase.
    /// Must be called after super.didMove(to:) finishes setting up the scene.
    func restoreWalls(from snapshot: WallSnapshot) {
        for (side, wall) in walls {
            switch side {
            case .top:    wall.repair(to: snapshot.topHealth)
            case .bottom: wall.repair(to: snapshot.bottomHealth)
            case .left:   wall.repair(to: snapshot.leftHealth)
            case .right:  wall.repair(to: snapshot.rightHealth)
            }
        }
        baseNode.health = snapshot.baseHealth
        player.health   = snapshot.playerHealth
    }
}
