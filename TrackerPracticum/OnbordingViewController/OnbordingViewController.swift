//
//  PageViewController.swift
//  TrackerPracticum
//
//  Created by Konstantin on 30.12.2026.
//

import UIKit

protocol OnbordingViewControllerDelegate: AnyObject {
    func onbordingDidFinish()
}

final class OnbordingViewController: UIViewController {
    
    private let pageView = PageViewController()
    private let button = UIButton() 
    
    weak var delegate: OnbordingViewControllerDelegate?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupPageView()
        setupButton()
    } 
    
    private func setupPageView() {
        addChild(pageView)
        view.addSubview(pageView.view)
        pageView.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            pageView.view.topAnchor.constraint(equalTo: view.topAnchor),
            pageView.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            pageView.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageView.view.trailingAnchor
                .constraint(equalTo: view.trailingAnchor)
        ])
        
        pageView.didMove(toParent: self)
       
    }
    
    private func setupButton() {
        view.addSubview(button)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        button.setTitle("Вот это технологии!", for: .normal)
        button.backgroundColor = .black
        button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
        button.layer.cornerRadius = 16
        
        NSLayoutConstraint.activate([
            button.bottomAnchor
                .constraint(equalTo: view.bottomAnchor, constant: -84),
            button.trailingAnchor
                .constraint(equalTo: view.trailingAnchor, constant: -20),
            button.leadingAnchor
                .constraint(equalTo: view.leadingAnchor, constant: 20),
            button.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    @objc
    private func buttonTapped() {
        guard let currentPage = pageView.viewControllers?.first else {
            return 
        }
        guard let currentIndex = pageView.pages.firstIndex(of: currentPage) else {
            return 
        }
        
        let nextIndex = currentIndex + 1
        
        guard nextIndex < pageView.pages.count else {
            UserDefaults.standard.set(true, forKey: "hasSeenOnbording")
            delegate?.onbordingDidFinish()
            return
            
        }
        
        let first = pageView.pages[nextIndex]
        
        pageView
            .setViewControllers(
                [first],
                direction: .forward,
                animated: true
            )
        
        pageView.pageControl.currentPage = nextIndex
        
    
    }
}
