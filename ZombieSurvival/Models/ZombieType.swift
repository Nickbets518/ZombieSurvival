import UIKit

enum ZombieType: CaseIterable {
    case basic
    case runner
    case tank
    case exploder

    var maxHealth: CGFloat {
        switch self {
        case .basic:    return 60
        case .runner:   return 30
        case .tank:     return 200
        case .exploder: return 80
        }
    }

    var speed: CGFloat {
        switch self {
        case .basic:    return 55
        case .runner:   return 120
        case .tank:     return 30
        case .exploder: return 60
        }
    }

    var damage: CGFloat {
        switch self {
        case .basic:    return 10
        case .runner:   return 5
        case .tank:     return 25
        case .exploder: return 80   // AoE on death
        }
    }

    var attackInterval: TimeInterval {
        switch self {
        case .basic:    return 1.0
        case .runner:   return 0.7
        case .tank:     return 1.5
        case .exploder: return 0.8
        }
    }

    var metalDrop: Int {
        switch self {
        case .basic:    return 5
        case .runner:   return 3
        case .tank:     return 15
        case .exploder: return 10
        }
    }

    var scoreDrop: Int {
        switch self {
        case .basic:    return 10
        case .runner:   return 8
        case .tank:     return 40
        case .exploder: return 25
        }
    }

    var color: UIColor {
        switch self {
        case .basic:    return UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1)
        case .runner:   return UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1)
        case .tank:     return UIColor(red: 0.5, green: 0.0, blue: 0.5, alpha: 1)
        case .exploder: return UIColor(red: 0.0, green: 0.7, blue: 0.2, alpha: 1)
        }
    }

    var size: CGSize {
        switch self {
        case .basic:    return CGSize(width: 28, height: 28)
        case .runner:   return CGSize(width: 22, height: 22)
        case .tank:     return CGSize(width: 40, height: 40)
        case .exploder: return CGSize(width: 30, height: 30)
        }
    }

    /// Which zombie types appear starting at a given wave
    static func available(forWave wave: Int) -> [ZombieType] {
        var pool: [ZombieType] = [.basic]
        if wave >= 3 { pool.append(.runner) }
        if wave >= 5 { pool.append(.tank) }
        if wave >= 7 { pool.append(.exploder) }
        return pool
    }

    /// Weighted random pick from the available pool
    static func random(forWave wave: Int) -> ZombieType {
        let pool = available(forWave: wave)
        // Weight toward basic/runner early, harder types later
        var weighted: [ZombieType] = []
        for type_ in pool {
            switch type_ {
            case .basic:    weighted += Array(repeating: type_, count: 5)
            case .runner:   weighted += Array(repeating: type_, count: 3)
            case .tank:     weighted += Array(repeating: type_, count: 2)
            case .exploder: weighted += Array(repeating: type_, count: 2)
            }
        }
        return weighted.randomElement() ?? .basic
    }
}
