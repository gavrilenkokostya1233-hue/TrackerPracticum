//
//  TrackerCell.swift
//  TrackerPracticum
//
//  Created by Konstantin on 30.11.2026.
//

import UIKit

final class TrackerCell: UICollectionViewCell {
    
    //MARK: Variables
    static let identifier = "TrackerCell"
    
    private var trackerId: UUID?
    private let cardView = UIView()
    private let plusButton = UIButton()
    private let dayLabel = UILabel()
    private lazy var stackView = UIStackView(arrangedSubviews: [dayLabel, plusButton])
    private let smileLabel = UILabel()
    private let titleLabel = UILabel()
    
    weak var delegate: TrackerCellDelegate?
    
    // MARK: Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(cardView)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        
        cardView.layer.cornerRadius = 15
        cardView.layer.masksToBounds = true
        
        setupStackView()
        setupSmileLabel()
        setupActionLabel()
        
        NSLayoutConstraint.activate([
            cardView.leadingAnchor
                .constraint(equalTo:contentView.leadingAnchor),
            cardView.trailingAnchor
                .constraint(equalTo:contentView.trailingAnchor),
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.heightAnchor.constraint(equalToConstant: 90),
            plusButton.heightAnchor.constraint(equalToConstant: 34),
            plusButton.widthAnchor.constraint(equalToConstant: 34),
            stackView.topAnchor
                .constraint(equalTo: cardView.bottomAnchor, constant: 10),
            stackView.leadingAnchor
                .constraint(equalTo: contentView.leadingAnchor, constant: 12),
            stackView.trailingAnchor
                .constraint(equalTo: contentView.trailingAnchor, constant: -12),
            smileLabel.heightAnchor.constraint(equalToConstant: 24),
            smileLabel.widthAnchor.constraint(equalToConstant: 24),
            smileLabel.topAnchor
                .constraint(equalTo: cardView.topAnchor, constant: 12),
            smileLabel.leadingAnchor
                .constraint(equalTo: cardView.leadingAnchor, constant: 12),
            titleLabel.leadingAnchor
                .constraint(equalTo: cardView.leadingAnchor, constant: 12),
            titleLabel.bottomAnchor
                .constraint(equalTo: cardView.bottomAnchor, constant: -12),
            titleLabel.trailingAnchor
                .constraint(equalTo: cardView.trailingAnchor, constant: -12)
            
        ])
    }
    
    // MARK: FormatDaysText
    private func formatDaysText(_ num: Int) -> String {
        let lastNum = num % 10
        let lastTwoNum = num % 100
        if lastTwoNum >= 11 && lastTwoNum <= 14 { return "\(num) дней"}
        if lastNum == 1 { return "\(num) день"}
        if lastNum >= 2 && lastNum <= 4 { return "\(num) дня"}
        return "\(num) дней"
    }
    
    //MARK: Configure
    func configure(with tracker: Tracker, isCompleted: Bool, count: Int) {
        titleLabel.text = tracker.name
        smileLabel.text = tracker.emoji
        cardView.backgroundColor = tracker.color
        trackerId = tracker.id
        
        if isCompleted {
            plusButton.setImage(UIImage(systemName: "checkmark"), for: .normal)
            let color = tracker.color
            plusButton.backgroundColor = color.withAlphaComponent(0.3)
        } else {
            plusButton.setImage(UIImage(systemName: "plus"), for: .normal)
            plusButton.backgroundColor = tracker.color
        }
        
        let textForTheDayLabel = formatDaysText(count)
        dayLabel.text = textForTheDayLabel
    }
    
    // MARK: SetupSmileLabel
    private func setupSmileLabel() {
        cardView.addSubview(smileLabel)
        smileLabel.translatesAutoresizingMaskIntoConstraints = false
        smileLabel.font = .systemFont(ofSize: 14)
        smileLabel.backgroundColor = UIColor.white.withAlphaComponent(0.5)
        smileLabel.textAlignment = .center
        smileLabel.clipsToBounds = true
        smileLabel.layer.cornerRadius = 12
    }
    
    // MARK: SetupActionLabel
    private func setupActionLabel() {
        cardView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textColor = .white
        titleLabel.font = .boldSystemFont(ofSize: 12)
        
    }
    
    // MARK: SetupStackView
    private func setupStackView() {
        contentView.addSubview(stackView)
        stackView.axis = .horizontal
        stackView.translatesAutoresizingMaskIntoConstraints = false
        plusButton.setImage(UIImage(systemName: "plus"), for: .normal)
        plusButton.backgroundColor = .red
        plusButton.clipsToBounds = true
        plusButton.layer.cornerRadius = 17
        plusButton.tintColor = .white
        plusButton
            .addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)   
        dayLabel.text = "0 дней"
        dayLabel.font = .systemFont(ofSize: 12)
        
        
    }
    
    // MARK: PlusButtonTapped
    @objc private func plusButtonTapped() {
        guard let id = trackerId else { return }
        delegate?.didTapPlus(id: id)
    }
    
    

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}
