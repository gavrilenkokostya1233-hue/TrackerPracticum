//
//  CategoryHeaderView.swift
//  TrackerPracticum
//
//  Created by Konstantin on 04.12.2026.
//

import UIKit

final class CategoryHeaderView: UICollectionReusableView {
    
    static let identifier = "Heading"
    
    let headLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        addSubview(headLabel)
        headLabel.translatesAutoresizingMaskIntoConstraints = false
        headLabel.font = .systemFont(ofSize: 19, weight: .semibold)
        headLabel.textColor = .black
        
        NSLayoutConstraint.activate([
            headLabel.leadingAnchor
                .constraint(equalTo: leadingAnchor, constant: 12),
            headLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            headLabel.trailingAnchor
                .constraint(equalTo: trailingAnchor, constant: 12)
        ])
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}
