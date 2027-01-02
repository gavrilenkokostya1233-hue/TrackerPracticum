//
//  NewCategoryViewModel.swift
//  TrackerPracticum
//
//  Created by Konstantin on 02.01.2027.
//

import Foundation

final class NewCategoryViewModel {

    var onSaveStateChange: Binding<Bool>?
    var onErrorStateChange: Binding<String?>?
    var onCategoryCreated: Binding<TrackerCategory>?

    private let categoryStore: TrackerCategoryStore
    private var title: String = ""

    init(categoryStore: TrackerCategoryStore) {
        self.categoryStore = categoryStore
    }

    func titleDidChange(_ text: String?) {
        title = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        onErrorStateChange?(nil)
        onSaveStateChange?(!title.isEmpty)
    }

    func saveTapped() {
        guard !title.isEmpty else {
            onSaveStateChange?(false)
            return
        }

        do {
            let coreDataCategory = try categoryStore.fetchOrCreateCategory(title: title)
            let category = TrackerCategory(
                title: coreDataCategory.title ?? title,
                trackers: []
            )
            onErrorStateChange?(nil)
            onCategoryCreated?(category)
        } catch {
            onSaveStateChange?(false)
            onErrorStateChange?("Не удалось сохранить категорию")
        }
    }
}
