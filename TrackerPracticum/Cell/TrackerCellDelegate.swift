//
//  TrackerCellDelegate.swift
//  TrackerPracticum
//
//  Created by Konstantin on 07.12.2026.
//

import UIKit

protocol TrackerCellDelegate: AnyObject {
    func didTapPlus(id: UUID)
}
