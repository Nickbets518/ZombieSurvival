import Foundation

struct PhysicsCategory {
    static let none:    UInt32 = 0
    static let zombie:  UInt32 = 0b00001   //  1
    static let wall:    UInt32 = 0b00010   //  2
    static let bullet:  UInt32 = 0b00100   //  4
    static let base:    UInt32 = 0b01000   //  8
    static let player:  UInt32 = 0b10000   // 16
}
