//
//  TabBarController.swift
//  TrackerPracticum
//
//  Created by Konstantin on 27.10.2026.
//

import UIKit
import Foundation

final class TabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard UIApplication.shared.delegate is AppDelegate else { return }
        
        let appearance = UITabBarAppearance()
        let trackerVC = TrackersViewController()
        let statisticVC = StatisticViewController()
        let trackerNav = UINavigationController(rootViewController: trackerVC)
        
        viewControllers = [trackerNav, statisticVC]
        
        trackerVC.tabBarItem = UITabBarItem(
            title: "Трекеры",
            image: UIImage(named: "TabBarLogoTrackersActive"),
            selectedImage: nil
        )
        
        statisticVC.tabBarItem = UITabBarItem(
            title: "Статистика",
            image: UIImage(named: "TabBarLogoStatistic"),
            selectedImage: nil
        )
        
        appearance.configureWithOpaqueBackground()
        appearance.shadowColor = .systemGray4
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    
    }
}
