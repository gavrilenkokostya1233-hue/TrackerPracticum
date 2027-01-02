//
//  OnbordingPageViewController.swift
//  TrackerPracticum
//
//  Created by Konstantin on 30.12.2026.
//

import UIKit

class OnbordingPageViewController: UIViewController {
    
    private let imageOnbording: UIImage
    private let text: String
    
    private let imageView = UIImageView()
    private let textLabel = UILabel()
    
    init(imageOnbording: UIImage, text: String) {
        self.imageOnbording = imageOnbording
        self.text = text
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupImageView()
        setupTextLabel()
    }
    
    // MARK: setupTextLabel
    private func setupTextLabel() {
        view.addSubview(textLabel)
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        
        textLabel.text = text
        textLabel.font = .systemFont(ofSize: 32, weight: .bold)
        textLabel.textAlignment = .center
        textLabel.numberOfLines = 0
        
        NSLayoutConstraint.activate([
            textLabel.trailingAnchor
                .constraint(equalTo: view.trailingAnchor, constant: -16),
            textLabel.leadingAnchor
                .constraint(equalTo: view.leadingAnchor, constant: 16),
            textLabel.bottomAnchor
                .constraint(equalTo: view.bottomAnchor, constant: -304)
        ])
    }
    
    // MARK: setupImageView
    private func setupImageView() {
        view.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        imageView.image = imageOnbording
        imageView.contentMode = .scaleAspectFit
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.topAnchor, constant: 0),
            imageView.bottomAnchor
                .constraint(equalTo: view.bottomAnchor, constant: 0),
            imageView.trailingAnchor
                .constraint(equalTo: view.trailingAnchor, constant: 0),
            imageView.leadingAnchor
                .constraint(equalTo: view.leadingAnchor, constant: 0)
        ])
        
    }
}
