//
//  CategoriesViewController.swift
//  TrackerPracticum
//
//  Created by Konstantin on 02.01.2027.
//

import UIKit

final class CategoriesViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let emptyStateView = UIStackView()
    private let emptyImageView = UIImageView(image: UIImage(named: "Star"))
    private let emptyLabel = UILabel()
    private let addCategoryButton = UIButton(type: .system)

    private var viewModel: CategoriesViewModel?
    private var categoryTitles: [String] = []
    private var selectedTitle: String?

    var onCategorySelected: Binding<String>?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupUI()
        setupLayout()
        applyCurrentState()
        viewModel?.viewDidLoad()
    }

    func initialize(viewModel: CategoriesViewModel) {
        self.viewModel = viewModel
        bind()
        if isViewLoaded {
            applyCurrentState()
            viewModel.viewDidLoad()
        }
    }

    private func setupNavigationBar() {
        title = "Категория"
        navigationItem.largeTitleDisplayMode = .never

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 16, weight: .medium),
            .foregroundColor: UIColor.label
        ]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
    }

    private func bind() {
        guard let viewModel else { return }

        viewModel.onCategoriesChange = { [weak self] titles in
            self?.categoryTitles = titles
            self?.tableView.reloadData()
        }

        viewModel.onSelectedCategoryChange = { [weak self] selectedTitle in
            self?.selectedTitle = selectedTitle
            self?.tableView.reloadData()
        }

        viewModel.onEmptyStateChange = { [weak self] isEmpty in
            self?.emptyStateView.isHidden = !isEmpty
            self?.tableView.isHidden = isEmpty
        }
    }

    private func applyCurrentState() {
        guard let viewModel else { return }
        let titles = viewModel.categories.map { $0.title }
        categoryTitles = titles
        selectedTitle = viewModel.selectedCategoryTitle
        emptyStateView.isHidden = !titles.isEmpty
        tableView.isHidden = titles.isEmpty
        tableView.reloadData()
    }

    @objc
    private func didTapAddCategory() {
        guard let viewModel else { return }

        let newCategoryVM = NewCategoryViewModel(categoryStore: viewModel.categoryStore)
        let newCategoryVC = NewCategoryViewController()

        newCategoryVM.onCategoryCreated = { [weak self, weak newCategoryVC] category in
            self?.viewModel?.categoryDidCreate(category)
            newCategoryVC?.dismiss(animated: true)
        }

        newCategoryVC.initialize(viewModel: newCategoryVM)

        let navVC = UINavigationController(rootViewController: newCategoryVC)
        present(navVC, animated: true)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        tableView.backgroundColor = .clear
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryCell")

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = 18
        paragraphStyle.maximumLineHeight = 18
        paragraphStyle.alignment = .center

        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .medium),
            .foregroundColor: UIColor.label,
            .paragraphStyle: paragraphStyle
        ]

        emptyLabel.attributedText = NSAttributedString(
            string: "Привычки и события можно\nобъединить по смыслу",
            attributes: attributes
        )
        emptyLabel.adjustsFontForContentSizeCategory = false
        emptyLabel.numberOfLines = 2

        emptyImageView.contentMode = .scaleAspectFit
        emptyStateView.axis = .vertical
        emptyStateView.spacing = 8
        emptyStateView.alignment = .center
        emptyStateView.addArrangedSubview(emptyImageView)
        emptyStateView.addArrangedSubview(emptyLabel)

        addCategoryButton.setTitle("Добавить категорию", for: .normal)
        addCategoryButton.setTitleColor(.systemBackground, for: .normal)
        addCategoryButton.backgroundColor = .label
        addCategoryButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        addCategoryButton.layer.cornerRadius = 16
        addCategoryButton.addTarget(self, action: #selector(didTapAddCategory), for: .touchUpInside)
    }

    private func setupLayout() {
        [tableView, emptyStateView, addCategoryButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),

            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: addCategoryButton.topAnchor, constant: -16),

            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            addCategoryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addCategoryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addCategoryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            addCategoryButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}

extension CategoriesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        categoryTitles.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)
        let title = categoryTitles[indexPath.row]
        cell.textLabel?.text = title
        cell.backgroundColor = .systemGray6
        cell.selectionStyle = .none
        cell.accessoryType = (title == selectedTitle) ? .checkmark : .none
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel?.selectCategory(at: indexPath.row)
        if let title = viewModel?.selectedCategoryTitle {
            onCategorySelected?(title)
        }

        if let navigationController, navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}
