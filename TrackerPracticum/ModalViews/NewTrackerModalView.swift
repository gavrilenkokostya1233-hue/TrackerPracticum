//
//  CreateTrackerModalView.swift
//  TrackerPracticum
//
//  Created by Konstantin on 12.12.2026.
//

import UIKit

protocol NewTrackerDelegate: AnyObject {
    func didCreateTracker(_ tracker: Tracker)
}

final class NewTrackerModalView: UIViewController {
    
    private let emojis = ["🙂", "😻", "🌺", "🐶", "❤️", "😱",
                          "😇", "😡", "🥶", "🤔", "🙌", "🍔",
                          "🥦", "🏓", "🥇", "🎸", "🏝️", "😪"]
    
    private let colors: [UIColor] = [
        UIColor(hex: 0xFD4C49), UIColor(hex: 0xFF881E), UIColor(hex: 0x007BFA),
        UIColor(hex: 0x6E44FE), UIColor(hex: 0x33CF69), UIColor(hex: 0xE66DD4),
        UIColor(hex: 0xF9D4D4), UIColor(hex: 0x34A7FE), UIColor(hex: 0x46E69D),
        UIColor(hex: 0x35347C), UIColor(hex: 0xFF674D), UIColor(hex: 0xFF99CC),
        UIColor(hex: 0xF6C48B), UIColor(hex: 0x7994F5), UIColor(hex: 0x832CF1),
        UIColor(hex: 0xAD56DA), UIColor(hex: 0x8D72E6), UIColor(hex: 0x2FD058)
    ]
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private var selectedEmojiIndex: Int?
    private var selectedColorIndex: Int?

    private let emojiTitleLabel = UILabel()
    private let colorTitleLabel = UILabel()
    private lazy var emojiCollection = makeCollection()
    private lazy var colorCollection = makeCollection()
    
    weak var delegate: NewTrackerDelegate?
    private var selectedDays: [Weekday] = []
    private let createButton = UIButton()
    private let cancelButton = UIButton()
    private let categoryButton = UIButton()
    private let sheduleButton = UIButton()
    private let nameTextField = UITextField()
    
    let separatorLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = UIColor.gray.withAlphaComponent(0.3)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var settingsStackView = UIStackView(
        arrangedSubviews: [categoryButton, sheduleButton])
    lazy var createTrackerStackView = UIStackView(
        arrangedSubviews: [cancelButton, createButton])
    
    // MARK: ViewDidLoad
    override func viewDidLoad() {
        super.viewDidLoad()
        nameTextField.delegate = self
        nameTextField.returnKeyType = .done
        view.backgroundColor = .systemBackground
        
        title = "Новая привычка"
        setupCreateTrackersStackView()
        setupScrollView()
        setupNameTextField()
        setupSettingStackView()
        setupSelectionCollections()
        createButton.isEnabled = false
        nameTextField.addTarget(self, action: #selector(updateCreateButton), for: .editingChanged)
        sheduleButton.addTarget(self, action: #selector(sheduleTapped), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)
        
    }
    
    @objc private func didTapDone() {
        view.endEditing(true)
    }
    
    @objc func cancelTapped() {
        dismiss(animated: true)
    }
    
    // MARK: SetupArrow
    private func setupArrow() -> UIImageView {
        let arrow: UIImageView = {
            let img = UIImageView(image: UIImage(systemName: "chevron.right"))
            img.tintColor = .gray
            img.translatesAutoresizingMaskIntoConstraints = false
            return img
        }()
        return arrow
    }
    
    // MARK: setupCreateTrackersStackView
    private func setupCreateTrackersStackView() {
        view.addSubview(createTrackerStackView)
        createTrackerStackView.translatesAutoresizingMaskIntoConstraints = false
        createTrackerStackView.axis = .horizontal
        createTrackerStackView.spacing = 5
        createTrackerStackView.distribution = .fillEqually
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.borderColor = UIColor.red.cgColor
        cancelButton.setTitle("Отменить", for: .normal)
        cancelButton.setTitleColor(.colorSection11, for: .normal)
        createButton.setTitle("Создать", for: .normal)
        createButton.setTitleColor(.white, for: .normal)
        createButton.backgroundColor = .lightGray
        createButton.layer.cornerRadius = 16
        cancelButton.layer.cornerRadius = 16
        cancelButton
            .addTarget(
                self,
                action: #selector(cancelTapped),
                for: .touchUpInside
            )
        
        
        createTrackerStackView.bottomAnchor
            .constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: 0
            ).isActive = true
        createTrackerStackView.trailingAnchor
            .constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ).isActive = true
        createTrackerStackView.leadingAnchor
            .constraint(equalTo: view.leadingAnchor, constant: 16).isActive = true
        createTrackerStackView.heightAnchor
            .constraint(equalToConstant: 60).isActive = true
        
        
    }
    
    //MARK: setupSettingStackView
    private func setupSettingStackView() {
        let sheduleArrow = setupArrow()
        let categoryArrow = setupArrow()
        var categoryConfig = UIButton.Configuration.plain()
        var sheduleConfig = UIButton.Configuration.plain()
        
        contentView.addSubview(settingsStackView)
        sheduleButton.addSubview(separatorLabel)
        categoryButton.addSubview(categoryArrow)
        sheduleButton.addSubview(sheduleArrow)
        settingsStackView.translatesAutoresizingMaskIntoConstraints = false
        settingsStackView.axis = .vertical
        settingsStackView.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        settingsStackView.clipsToBounds = true
        settingsStackView.layer.cornerRadius = 12
        categoryConfig.title = "Категория"
        categoryConfig.baseForegroundColor = .black
        categoryConfig.contentInsets = NSDirectionalEdgeInsets(
            top: 0,
            leading: 16,
            bottom: 0,
            trailing: 16
        )
        sheduleConfig.title = "Расписание"
        sheduleConfig.baseForegroundColor = .black
        sheduleConfig.contentInsets = NSDirectionalEdgeInsets(
            top: 0,
            leading: 16,
            bottom: 0,
            trailing: 16
        )
        sheduleButton.configuration = sheduleConfig
        categoryButton.configuration = categoryConfig
        sheduleButton.contentHorizontalAlignment = .leading
        categoryButton.contentHorizontalAlignment = .leading
        settingsStackView.topAnchor
            .constraint(
                equalTo: nameTextField.bottomAnchor,
                constant: 24
            ).isActive = true
        settingsStackView.leadingAnchor
            .constraint(
                equalTo: contentView.leadingAnchor,
                constant: 16
            ).isActive = true
        settingsStackView.trailingAnchor
            .constraint(equalTo: contentView.trailingAnchor, constant: -16).isActive = true 
        sheduleButton.heightAnchor
            .constraint(equalToConstant: 75).isActive = true
        categoryButton.heightAnchor.constraint(equalToConstant: 75).isActive = true 
        
        categoryArrow.centerYAnchor
            .constraint(
                equalTo: categoryButton.centerYAnchor,
                constant: 0
            ).isActive = true
        categoryArrow.trailingAnchor.constraint(equalTo: categoryButton.trailingAnchor, constant: -16).isActive = true
        sheduleArrow.centerYAnchor
            .constraint(equalTo: sheduleButton.centerYAnchor, constant: 0).isActive = true
        sheduleArrow.trailingAnchor
            .constraint(
                equalTo: sheduleButton.trailingAnchor,
                constant: -16
            ).isActive = true
        separatorLabel.trailingAnchor
            .constraint(
                equalTo: sheduleButton.trailingAnchor,
                constant: -16
            ).isActive = true
        separatorLabel.leadingAnchor
            .constraint(
                equalTo: sheduleButton.leadingAnchor,
                constant: 16
            ).isActive = true
        separatorLabel.topAnchor
            .constraint(equalTo: sheduleButton.topAnchor).isActive = true
        separatorLabel.heightAnchor
            .constraint(equalToConstant: 1).isActive = true
        
    }
    
    private func makeCollection() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 52, height: 52)
        layout.minimumInteritemSpacing = 0
        layout.minimumLineSpacing = 0
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.isScrollEnabled = false
        collection.backgroundColor = .clear
        collection.translatesAutoresizingMaskIntoConstraints = false
        collection.dataSource = self
        collection.delegate = self
        return collection
    }
    
    // MARK: setupSelectionCollections
    private func setupSelectionCollections() {
        emojiTitleLabel.text = "Emoji"
        colorTitleLabel.text = "Цвет"
        [emojiTitleLabel, colorTitleLabel].forEach {
            $0.font = .boldSystemFont(ofSize: 19)
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        contentView.addSubview(emojiCollection)
        contentView.addSubview(colorCollection)
        emojiCollection.register(EmojiCell.self, forCellWithReuseIdentifier: EmojiCell.identifier)
        colorCollection.register(ColorCell.self, forCellWithReuseIdentifier: ColorCell.identifier)

        NSLayoutConstraint.activate([
            emojiTitleLabel.topAnchor.constraint(equalTo: settingsStackView.bottomAnchor, constant: 32),
            emojiTitleLabel.leadingAnchor
                .constraint(equalTo: contentView.leadingAnchor, constant: 30),

            emojiCollection.topAnchor.constraint(equalTo: emojiTitleLabel.bottomAnchor, constant: 16),
            emojiCollection.leadingAnchor
                .constraint(equalTo: contentView.leadingAnchor, constant: 23),
            emojiCollection.trailingAnchor
                .constraint(equalTo: contentView.trailingAnchor, constant: -23),
            emojiCollection.heightAnchor.constraint(equalToConstant: 156),

            colorTitleLabel.topAnchor.constraint(equalTo: emojiCollection.bottomAnchor, constant: 24),
            colorTitleLabel.leadingAnchor
                .constraint(equalTo: contentView.leadingAnchor, constant: 32),

            colorCollection.topAnchor.constraint(equalTo: colorTitleLabel.bottomAnchor, constant: 16),
            colorCollection.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            colorCollection.leadingAnchor
                .constraint(equalTo: contentView.leadingAnchor, constant: 23),
            colorCollection.trailingAnchor
                .constraint(equalTo: contentView.trailingAnchor, constant: -23),
            colorCollection.heightAnchor.constraint(equalToConstant: 156)
        ])
    }
    
    //MARK: setupNameTextField
    private func setupNameTextField() {
        let leftContainer = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
        nameTextField.frame = CGRect(x: 12, y: 0, width: 18, height: 36)
        nameTextField.addSubview(leftContainer)
        contentView.addSubview(nameTextField)
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.placeholder = "Введите название трекера"
        nameTextField.backgroundColor = .systemGray6
        nameTextField.layer.cornerRadius = 16
        nameTextField.leftView = leftContainer
        nameTextField.leftViewMode = .always
        nameTextField.topAnchor
            .constraint(
                equalTo: contentView.topAnchor,
                constant: 24
            ).isActive = true
        nameTextField.leadingAnchor
            .constraint(
                equalTo: contentView.leadingAnchor,
                constant: 30
            ).isActive = true
        nameTextField.trailingAnchor
            .constraint(
                equalTo: contentView.trailingAnchor,
                constant: -30
            ).isActive = true
        nameTextField.heightAnchor.constraint(equalToConstant: 75).isActive = true
    }
    
    @objc private func sheduleTapped() {
        let vc = SheduleModalViewController()
        vc.delegate = self
        vc.selectedDays = selectedDays
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func updateCreateButton() {
        guard selectedEmojiIndex != nil, selectedColorIndex != nil else { return }
        let name = (nameTextField.text ?? "").trimmingCharacters(in: .whitespaces)
        let isReady = !name.isEmpty && !selectedDays.isEmpty
        createButton.isEnabled = isReady
        createButton.backgroundColor = isReady ? .black : .lightGray
    }
    
    @objc private func createTapped() {
        let tracker = Tracker(
            id: UUID(),
            name: nameTextField.text ?? "",
            color: colors[selectedColorIndex ?? 1],    
            emoji: emojis[selectedEmojiIndex ?? 1],           
            schedule: selectedDays
        )
        delegate?.didCreateTracker(tracker)
        dismiss(animated: true)
    }
    
    // MARK: setupScrollView
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: createTrackerStackView.topAnchor, constant: -16),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }
}

extension NewTrackerModalView: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newLength = currentText.count - range.length + string.count
        return newLength <= 38
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true 
    }
}

extension NewTrackerModalView: SheduleDelegate {
    func didSelectSchedule(_ days: [Weekday]) {
        selectedDays = days
        updateCreateButton()
    }
}

extension NewTrackerModalView: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView == emojiCollection ? emojis.count : colors.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == emojiCollection {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCell.identifier, for: indexPath) as? EmojiCell
            else { return UICollectionViewCell() }
            cell.configure(emoji: emojis[indexPath.item],
                           isChosen: indexPath.item == selectedEmojiIndex)
            return cell
        } else {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ColorCell.identifier, for: indexPath) as? ColorCell
            else { return UICollectionViewCell() }
            cell.configure(color: colors[indexPath.item],
                           isChosen: indexPath.item == selectedColorIndex)
            return cell
        }
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView === emojiCollection {
            selectedEmojiIndex = indexPath.item
        } else {
            selectedColorIndex = indexPath.item
        }
        collectionView.reloadData()
        updateCreateButton()
    }
}

