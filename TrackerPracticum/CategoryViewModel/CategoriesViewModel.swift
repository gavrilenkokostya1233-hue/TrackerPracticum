//
//  CategoriesViewModel.swift
//  TrackerPracticum
//
//  Created by Konstantin on 02.01.2027.
//

import Foundation

typealias Binding<T> = (T) -> Void

final class CategoriesViewModel {

    var onCategoriesChange: Binding<[String]>?
    var onSelectedCategoryChange: Binding<String?>?
    var onEmptyStateChange: Binding<Bool>?

    let categoryStore: TrackerCategoryStore
    let trackerStore: TrackerStore

    private(set) var categories: [TrackerCategory] = [] {
        didSet {
            let titles = categories.map { $0.title }
            onCategoriesChange?(titles)
            onEmptyStateChange?(titles.isEmpty)
        }
    }

    private(set) var selectedCategoryTitle: String? {
        didSet {
            onSelectedCategoryChange?(selectedCategoryTitle)
        }
    }

    init(
        categoryStore: TrackerCategoryStore,
        trackerStore: TrackerStore,
        selectedCategoryTitle: String? = nil
    ) {
        self.categoryStore = categoryStore
        self.trackerStore = trackerStore
        self.selectedCategoryTitle = selectedCategoryTitle
    }

    func viewDidLoad() {
        loadCategories()
    }

    func loadCategories() {
        do {
            categories = try categoryStore.fetchCategories(trackerStore: trackerStore)
        } catch {
            categories = []
        }
    }

    func selectCategory(at index: Int) {
        guard categories.indices.contains(index) else { return }
        selectedCategoryTitle = categories[index].title
    }

    func categoryDidCreate(_ category: TrackerCategory) {
        loadCategories()
        selectedCategoryTitle = category.title
    }
}
