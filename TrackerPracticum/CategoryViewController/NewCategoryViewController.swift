//
//  NewCategoryViewController.swift
//  TrackerPracticum
//
//  Created by Konstantin on 02.01.2027.
//

import UIKit

final class NewCategoryViewController: UIViewController {

    private let titleLabel = UILabel()
    private let nameTextField = UITextField()
    private let errorLabel = UILabel()
    private let doneButton = UIButton(type: .system)

    private var viewModel: NewCategoryViewModel?
    var onFinish: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLayout()
        bind()
        setDoneButton(enabled: false)
    }

    func initialize(viewModel: NewCategoryViewModel) {
        self.viewModel = viewModel
        bind()
    }

    private func bind() {
        guard let viewModel else { return }

        viewModel.onSaveStateChange = { [weak self] isEnabled in
            self?.setDoneButton(enabled: isEnabled)
        }

        viewModel.onErrorStateChange = { [weak self] message in
            self?.setError(message)
        }
    }

    private func setDoneButton(enabled: Bool) {
        doneButton.isUserInteractionEnabled = enabled
        doneButton.backgroundColor = enabled ? .label : .systemGray3
    }

    private func setError(_ message: String?) {
        errorLabel.isHidden = message == nil
        errorLabel.text = message
    }

    @objc
    private func textFieldDidChange() {
        viewModel?.titleDidChange(nameTextField.text)
    }

    @objc
    private func didTapDoneButton() {
        viewModel?.saveTapped()
    }

    @objc
    private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        titleLabel.text = "Новая категория"
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textAlignment = .center

        nameTextField.placeholder = "Введите название категории"
        nameTextField.backgroundColor = .systemGray6
        nameTextField.layer.cornerRadius = 16
        nameTextField.font = .systemFont(ofSize: 17)
        nameTextField.returnKeyType = .done
        nameTextField.clearButtonMode = .whileEditing
        nameTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        nameTextField.leftViewMode = .always
        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)

        errorLabel.numberOfLines = 0
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 13)
        errorLabel.textAlignment = .center
        errorLabel.isHidden = true

        doneButton.setTitle("Готово", for: .normal)
        doneButton.setTitleColor(.white, for: .normal)
        doneButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        doneButton.layer.cornerRadius = 16
        doneButton.addTarget(self, action: #selector(didTapDoneButton), for: .touchUpInside)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func setupLayout() {
        [titleLabel, nameTextField, errorLabel, doneButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            nameTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            nameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 75),

            errorLabel.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 8),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}

extension NewCategoryViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
