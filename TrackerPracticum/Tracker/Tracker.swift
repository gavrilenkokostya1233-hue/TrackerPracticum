//
//  Tracker.swift
//  TrackerPracticum
//
//  Created by Konstantin on 18.11.2026.
//

import UIKit

enum Weekday: CaseIterable {
    case monday,tuesday, wednesday, thursday, friday, saturday, sunday
    
    var numberWeekday: Int {
        switch self {
        case.sunday:
            return 1
        case .monday:
            return 2
        case .tuesday:
            return 3
        case .wednesday:
            return 4
        case .thursday:
            return 5
        case .friday:
            return 6
        case .saturday:
            return 7
        }
    }
}

struct Tracker {
    let id: UUID
    let name: String
    let color: UIColor
    let emoji: String
    let schedule: [Weekday]
}
