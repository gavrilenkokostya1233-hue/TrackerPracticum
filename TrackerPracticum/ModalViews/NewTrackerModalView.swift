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
        setupNameTextField()
        setupSettingStackView()
        setupCreateTrackersStackView()
        createButton.isEnabled = false
        nameTextField.addTarget(self, action: #selector(updateCreateButton), for: .editingChanged)
        sheduleButton.addTarget(self, action: #selector(sheduleTapped), for: .touchUpInside)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)
        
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
        cancelButton.setTitle("Отмена", for: .normal)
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
        
        
        
        view.addSubview(settingsStackView)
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
            .constraint(equalTo: view.leadingAnchor, constant: 16).isActive = true 
        settingsStackView.trailingAnchor
            .constraint(equalTo: view.trailingAnchor, constant: -16).isActive = true 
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
    
    //MARK: setupNameTextField
    private func setupNameTextField() {
        view.addSubview(nameTextField)
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.placeholder = "Введите название трекера"
        nameTextField.backgroundColor = .systemGray6
        nameTextField.layer.cornerRadius = 16
        nameTextField.topAnchor
            .constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 24
            ).isActive = true
        nameTextField.leadingAnchor
            .constraint(
                equalTo: view.leadingAnchor,
                constant: 30
            ).isActive = true
        nameTextField.trailingAnchor
            .constraint(
                equalTo: view.trailingAnchor,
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
        let name = (nameTextField.text ?? "").trimmingCharacters(in: .whitespaces)
        let isReady = !name.isEmpty && !selectedDays.isEmpty
        createButton.isEnabled = isReady
        createButton.backgroundColor = isReady ? .black : .lightGray
    }
    
    @objc private func createTapped() {
        let tracker = Tracker(
            id: UUID(),
            name: nameTextField.text ?? "",
            color: .systemGreen,   // временно, цвета на этом экране нет
            emoji: "🙂",           // временно
            schedule: selectedDays
        )
        delegate?.didCreateTracker(tracker)
        dismiss(animated: true)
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

