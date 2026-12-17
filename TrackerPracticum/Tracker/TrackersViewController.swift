//
//  ViewController.swift
//  TrackerPracticum
//
//  Created by Konstantin on 27.10.2026.
//

import UIKit

final class TrackersViewController: UIViewController, UICollectionViewDelegateFlowLayout, UICollectionViewDataSource {

    private let collectionViewTrackers = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    
    private var currentDate = Date()
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []
    private var visibleCategories: [TrackerCategory] = []
    
    private let config = UIImage.SymbolConfiguration(weight: .bold)
    private let container = UIView()
    private let trackersLabel = UILabel()
    private let imageStarView = UIImageView(image: UIImage(named: "Star"))
    private let descriptionLabel = UILabel()
    private let dataLabel = UILabel()
    private let searchTextField = UITextField()
    lazy var stackView1 = UIStackView(
        arrangedSubviews: [trackersLabel, searchTextField]
    )
    lazy var stackView2 = UIStackView(
        arrangedSubviews: [imageStarView, descriptionLabel]
    )
    let datePicker = UIDatePicker()
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        searchTextField.delegate = self
        setupStackView1()
        setupStackView2()
        setupDataPicker()
        updateDateLabel()
        setupContainer()
        setupNavigationBar()
        setupCollectionViewTrackers()
        registerHeadLabel()
        
        testsData()
        updateVisibleCategories()
        updatePlaceholder()
        
        view.bringSubviewToFront(stackView2)
    }
    
    @objc func datePickerChanged() {
        currentDate = datePicker.date
        updateDateLabel()
        updateVisibleCategories()
        updatePlaceholder()
        collectionViewTrackers.reloadData()
    }

    
    // MARK: RegisterHeadLabel
    private func registerHeadLabel() {
        collectionViewTrackers
            .register(
                CategoryHeaderView.self,
                forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                withReuseIdentifier: CategoryHeaderView.identifier
            )
    }
    
    private func testsData() {
        let tracker = Tracker(
            id: UUID(),
            name: "Полить цветы",
            color: UIColor(named: "colorSection11") ?? .colorSection11,
            emoji: "😇",
            schedule: [.friday, .monday]
        )
        
        let tracker2 = Tracker(
            id: UUID(),
            name: "Попить воды",
            color: UIColor(named: "ColorSelection5") ?? .colorSelection5,
            emoji: "😙",
            schedule: [.friday, .thursday, .sunday]
        )
        
        let categories1 = TrackerCategory(
            title: "Домашний уют",
            trackers: [tracker]
        )
        
        let categories2 = TrackerCategory(
            title: "Радостные мелочи",
            trackers: [tracker2]
        )
        
        categories = [categories1, categories2]
        visibleCategories = categories
    }
    
    // MARK: updateVisibleCategories
    private func updateVisibleCategories() {
        let day = Calendar.current.component(
            .weekday,
            from: currentDate
        )
        
        var result: [TrackerCategory] = []
    
        for category in categories {
            let filtered = category.trackers.filter{ tracker in
                tracker.schedule.contains { weekday in
                    weekday.numberWeekday == day
                }
            }
            
            if !filtered.isEmpty {
                result.append(
                        TrackerCategory(
                            title: category.title,
                            trackers: filtered
                        )
                    )
            }
        }
        
        visibleCategories = result
        
        
    }
    
    // MARK: SetupCollectionViewTrackers
    
    private func setupCollectionViewTrackers() {
        view.addSubview(collectionViewTrackers)
        collectionViewTrackers.translatesAutoresizingMaskIntoConstraints = false
        collectionViewTrackers.topAnchor
            .constraint(equalTo: stackView1.bottomAnchor, constant: 30).isActive = true 
        collectionViewTrackers.leadingAnchor
            .constraint(equalTo: view.leadingAnchor, constant: 16).isActive = true 
        collectionViewTrackers.trailingAnchor
            .constraint(equalTo: view.trailingAnchor, constant: -16).isActive = true 
        collectionViewTrackers.bottomAnchor
            .constraint( equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 0
            ).isActive = true
        
        collectionViewTrackers
            .register(
                TrackerCell.self,
                forCellWithReuseIdentifier: TrackerCell.identifier
            )
        collectionViewTrackers.delegate = self
        collectionViewTrackers.dataSource = self
    }
    
    
    
    // MARK: SetupContainer
    private func setupContainer() {
        container.addSubview(dataLabel)
        container.addSubview(datePicker)
        
        dataLabel.translatesAutoresizingMaskIntoConstraints = false
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = .systemGray6
        container.layer.cornerRadius = 8
        container.clipsToBounds = true
        dataLabel.topAnchor
            .constraint(equalTo: container.topAnchor).isActive = true
        dataLabel.bottomAnchor
            .constraint(equalTo: container.bottomAnchor).isActive = true 
        dataLabel.trailingAnchor
            .constraint(equalTo: container.trailingAnchor).isActive = true 
        dataLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor).isActive = true 
        datePicker.topAnchor
            .constraint(equalTo: container.topAnchor).isActive = true
        datePicker.bottomAnchor
            .constraint(equalTo: container.bottomAnchor).isActive = true
        datePicker.trailingAnchor
            .constraint(equalTo: container.trailingAnchor).isActive = true
        datePicker.leadingAnchor
            .constraint(equalTo: container.leadingAnchor).isActive = true
        container.translatesAutoresizingMaskIntoConstraints = false
        container.widthAnchor
            .constraint(equalToConstant: 77).isActive = true 
        container.heightAnchor
            .constraint(
                equalToConstant: 34
            ).isActive = true
        dataLabel.textAlignment = .center
        
    }
    
    // MARK: UpdateDateLabel
    @objc private func updateDateLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yy"
        dataLabel.text = formatter.string(from: currentDate)
        collectionViewTrackers.reloadData()
        
    }
    // MARK: SetupNavigationBar
    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            customView: container
        )
        
        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus", withConfiguration: config),
            style: .plain,
            target: self,
            action: #selector(addTrackerTapped)
        )
        addButton.tintColor = .black
        navigationItem.leftBarButtonItem = addButton
        
    }
    
    // MARK: SetupDataPicker
    private func setupDataPicker() {
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.locale = Locale(identifier: "ru_RU")
        datePicker.alpha = 0.02
        datePicker
            .addTarget(
                self,
                action: #selector(datePickerChanged),
                for: .valueChanged
            )
        
    }
    
    // MARK: SetupStackView1
    private func setupStackView1() {
        view.addSubview(stackView1)
        stackView1.translatesAutoresizingMaskIntoConstraints = false 
        trackersLabel.text = "Трекеры"
        trackersLabel.font = .boldSystemFont(ofSize: 34)
        let magnifier = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        magnifier.tintColor = .ypGray
        searchTextField.leftView = magnifier
        searchTextField.leftViewMode = .unlessEditing
        searchTextField.placeholder = " Поиск"
        searchTextField.backgroundColor = .systemGray6
        searchTextField.layer.cornerRadius = 16
        
        stackView1.topAnchor
            .constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 5
            ).isActive = true
        stackView1.leadingAnchor
            .constraint(equalTo: view.leadingAnchor, constant: 16).isActive = true
        stackView1.trailingAnchor
            .constraint(equalTo: view.trailingAnchor, constant: -16).isActive = true
        searchTextField.heightAnchor.constraint(equalToConstant: 36).isActive = true
        stackView1.spacing = 7
        stackView1.axis = .vertical
    }
    
    // MARK: SetupStackView2
    private func setupStackView2() {
        view.addSubview(stackView2)
        stackView2.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = "Что будем отслеживать?"
        
        stackView2.centerYAnchor
            .constraint(equalTo: view.centerYAnchor, constant: 0).isActive = true 
        stackView2.centerXAnchor
            .constraint(equalTo: view.centerXAnchor, constant: 0).isActive = true 
        
        imageStarView.contentMode = .scaleAspectFit
        stackView2.axis = .vertical
        stackView2.spacing = 5
        
    }
    
    // MARK: updatePlaceholder
    private func updatePlaceholder() {
        stackView2.isHidden = !visibleCategories.isEmpty
    }

    
    // MARK: AddTrackerTapped
    @objc private func addTrackerTapped() {
        let vc = NewTrackerModalView()
        vc.delegate = self
        present(UINavigationController(rootViewController: vc), animated: true)
    }
    
    
    // MARK: MethodsCollection
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        
        guard let head = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: CategoryHeaderView.identifier,
            for: indexPath
        ) as? CategoryHeaderView else {
            return UICollectionReusableView()
        }
        head.headLabel.text = visibleCategories[indexPath.section].title
        return head
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: 19, height: 19)
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 12, left: 0, bottom: 16, right: 0)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.identifier,
            for: indexPath) as? TrackerCell else  {
            return UICollectionViewCell()
        }
        
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        let completedTrackerBool = completedTrackers.contains(
            where: {Calendar.current
                .isDate(
                    $0.date,
                    inSameDayAs: currentDate
                ) && tracker.id == $0.trackerId
            })
        cell.delegate = self
        let completedTrackerCount = completedTrackers.filter {
            $0.trackerId == tracker.id
        }.count
        cell
            .configure(
                with: tracker,
                isCompleted: completedTrackerBool,
                count: completedTrackerCount
            )
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize { 
        let minimumInteriteSpacing = collectionView.collectionViewLayout as? UICollectionViewFlowLayout
        guard let minimumInteriteSpacing = minimumInteriteSpacing else {
            return CGSize(width: 10, height: 10)
        }
        
        let spacing = minimumInteriteSpacing.minimumInteritemSpacing
        let width = collectionView.bounds.width
        let width2 = width - spacing
        let result = (width2 / 2)
        
        
        return CGSize(width: result, height: 148)
        
    }
}

// MARK: Extensions TrackersViewController
extension TrackersViewController: TrackerCellDelegate {
    func didTapPlus(id: UUID) {
        let date = currentDate
        let result = Calendar.current.compare(
            date,
            to: Date(),
            toGranularity: .day
        )
        
        guard result != .orderedDescending else {
            return
        }
        
        let indexCompletedTracker = completedTrackers.firstIndex(
            where: {
                $0.trackerId == id && Calendar.current
                    .isDate(date, inSameDayAs: $0.date)
            })
        
        if let indexCompletedTracker {
            completedTrackers.remove(at: indexCompletedTracker)
        } else {
            completedTrackers.append(TrackerRecord(trackerId: id, date: date))
        }
        collectionViewTrackers.reloadData()
        
    }
}

extension TrackersViewController: NewTrackerDelegate {
    func didCreateTracker(_ tracker: Tracker) {
        if categories.isEmpty {
            categories = [TrackerCategory(title: "Домашний уют", trackers: [tracker])]
        } else {
            let first = categories[0]
            categories[0] = TrackerCategory(
                title: first.title,
                trackers: first.trackers + [tracker]
            )
        }
        updateVisibleCategories()   
        updatePlaceholder()
        collectionViewTrackers.reloadData()
    }
}

extension TrackersViewController: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true 
    }
}
