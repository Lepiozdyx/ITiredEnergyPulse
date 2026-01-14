import Foundation
import SwiftUI

enum EnergyTime: String, Codable, CaseIterable {
    case morning
    case evening
}

struct EnergyEntry: Identifiable, Codable {
    var id = UUID()
    let date: Date
    let time: EnergyTime
    var scale: Int // 1-10
    var category: String
    var photoData: Data?
    var advice: String?
}

struct Category: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let isPositive: Bool
}

extension Category {
    static let morningNegative: [Category] = [
        "Didn't get enough sleep", "Bad weather", "Stress at work", "Sleeplessness", 
        "Conflict", "Disease", "Heavy sleep", "Anxiety", 
        "Malnutrition", "Overwork yesterday"
    ].map { Category(name: $0, isPositive: false) }
    
    static let morningPositive: [Category] = [
        "Good sleep", "Sunny weather", "Well rested", "Lightness", 
        "Joy", "Physical activity", "Meditation", "Rest yesterday", 
        "Family support", "Positive thoughts"
    ].map { Category(name: $0, isPositive: true) }
}

