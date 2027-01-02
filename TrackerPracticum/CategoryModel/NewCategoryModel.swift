//
//  NewCategoryModel.swift
//  TrackerPracticum
//
//  Created by Konstantin on 02.01.2027.
//

import Foundation

enum CategoryError: LocalizedError {
    case emptyTitle
    case tooLongTitle(maxLength: Int)

    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Название категории не может быть пустым"
        case .tooLongTitle(let maxLength):
            return "Название должно быть короче \(maxLength) символов"
        }
    }
}

final class NewCategoryModel {

    private let maxTitleLength = 40
    private let store: TrackerCategoryStore

    init(store: TrackerCategoryStore) {
        self.store = store
    }

    func createCategory(with title: String) -> Result<TrackerCategory, Error> {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            return .failure(CategoryError.emptyTitle)
        }

        if trimmed.count > maxTitleLength {
            return .failure(CategoryError.tooLongTitle(maxLength: maxTitleLength))
        }

        do {
            let categoryCoreData = try store.fetchOrCreateCategory(title: trimmed)
            let category = TrackerCategory(
                title: categoryCoreData.title ?? trimmed,
                trackers: []
            )
            return .success(category)
        } catch {
            return .failure(error)
        }
    }
}
