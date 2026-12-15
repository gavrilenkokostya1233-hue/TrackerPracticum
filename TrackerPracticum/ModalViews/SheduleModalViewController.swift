//
//  Shedule.swift
//  TrackerPracticum
//
//  Created by Konstantin on 14.12.2026.
//

import UIKit

extension Weekday {
    var title: String {
        switch self {
        case .monday: return "Понедельник"
        case .tuesday: return "Вторник"
        case .wednesday: return "Среда"
        case .thursday: return "Четверг"
        case .friday: return "Пятница"
        case .saturday: return "Суббота"
        case .sunday: return "Воскресенье"
        }
    }
}

protocol SheduleDelegate: AnyObject {
    func didSelectSchedule(_ days: [Weekday])
}

final class SheduleModalViewController: UIViewController {
    weak var delegate: SheduleDelegate?
    var selectedDays: [Weekday] = []
    private let tableView = UITableView()
    private let doneButton = UIButton()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Расписание"
        view.backgroundColor = .white
        setupDoneButton()
        setupTableView()
    }
    
    // MARK: setupTableView
    private func setupTableView() {
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.rowHeight = 75
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "DayCell")
        tableView.dataSource = self
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor
                .constraint(equalTo: doneButton.topAnchor, constant: -16)
        ])
    }
    
    // MARK: switchChanged
    @objc private func switchChanged(_ sender: UISwitch) {
        let day = Weekday.allCases[sender.tag]
        if sender.isOn {
            if !selectedDays.contains(day) { selectedDays.append(day) }
        } else {
            selectedDays.removeAll { $0 == day }
        }
    }
    
    private func setupDoneButton() {
        view.addSubview(doneButton)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.setTitle("Готово", for: .normal)
        doneButton.setTitleColor(.white, for: .normal)
        doneButton.backgroundColor = .black
        doneButton.layer.cornerRadius = 16
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        NSLayoutConstraint.activate([
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    @objc private func doneTapped() {
        delegate?.didSelectSchedule(selectedDays)
        navigationController?.popViewController(animated: true)
    }
}

extension SheduleModalViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Weekday.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DayCell", for: indexPath)
        let day = Weekday.allCases[indexPath.row]
        cell.textLabel?.text = day.title

        let daySwitch = UISwitch()
        daySwitch.tag = indexPath.row
        daySwitch.isOn = selectedDays.contains(day)
        daySwitch.addTarget(self, action: #selector(switchChanged), for: .valueChanged)
        cell.accessoryView = daySwitch
        return cell
    }
}
