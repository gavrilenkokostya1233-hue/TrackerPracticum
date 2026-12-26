//
//  TrackerCategoryStore.swift
//  TrackerPracticum
//
//  Created by Konstantin on 23.12.2026.
//

import CoreData
import UIKit

enum TrackerCategoryStoreError: Error {
    case decodingErrorInvalidTitle
    case appDelegateNotFound
}

struct TrackerCategoryStoreUpdate {
    struct Move: Hashable {
        let oldIndex: Int
        let newIndex: Int
    }

    let insertedIndexes: IndexSet
    let deletedIndexes: IndexSet
    let updatedIndexes: IndexSet
    let movedIndexes: Set<Move>
}

protocol TrackerCategoryStoreDelegate: AnyObject {
    func store(
        _ store: TrackerCategoryStore,
        didUpdate update: TrackerCategoryStoreUpdate
    )
}

final class TrackerCategoryStore: NSObject {
    private let context: NSManagedObjectContext
    private let fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData>

    weak var delegate: TrackerCategoryStoreDelegate?

    private var insertedIndexes: IndexSet?
    private var deletedIndexes: IndexSet?
    private var updatedIndexes: IndexSet?
    private var movedIndexes: Set<TrackerCategoryStoreUpdate.Move>?

    convenience init(useDefaultContext: Bool = true) throws {
        guard useDefaultContext,
              let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            throw TrackerCategoryStoreError.appDelegateNotFound
        }

        let context = appDelegate.persistentContainer.viewContext
        try self.init(context: context)
    }
    
    init(context: NSManagedObjectContext) throws {
        self.context = context

        let fetchRequest = TrackerCategoryCoreData.fetchRequest()
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(keyPath: \TrackerCategoryCoreData.title, ascending: true)
        ]

        let controller = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )

        self.fetchedResultsController = controller

        super.init()

        controller.delegate = self
        try controller.performFetch()
    }

    func createCategory(with title: String) throws -> TrackerCategoryCoreData {
        let categoryCoreData = TrackerCategoryCoreData(context: context)
        categoryCoreData.title = title
        try context.save()
        return categoryCoreData
    }

    func category(
        from categoryCoreData: TrackerCategoryCoreData,
        trackerStore: TrackerStore
    ) throws -> TrackerCategory {
        guard let title = categoryCoreData.title else {
            throw TrackerCategoryStoreError.decodingErrorInvalidTitle
        }

        let coreDataTrackers = (categoryCoreData.trackers as? Set<TrackerCoreData>) ?? []
        let trackers = try coreDataTrackers.map { try trackerStore.tracker(from: $0) }

        return TrackerCategory(
            title: title,
            trackers: trackers
        )
    }
    
    func fetchOrCreateCategory(title: String) throws -> TrackerCategoryCoreData {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "%K == %@", #keyPath(TrackerCategoryCoreData.title), title)
        request.fetchLimit = 1

        if let existing = try context.fetch(request).first {
            return existing
        }
        return try createCategory(with: title)
    }

    func fetchCategories(trackerStore: TrackerStore) throws -> [TrackerCategory] {
        let objects = fetchedResultsController.fetchedObjects ?? []
        return try objects.map { try category(from: $0, trackerStore: trackerStore) }
    }
}

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        insertedIndexes = IndexSet()
        deletedIndexes = IndexSet()
        updatedIndexes = IndexSet()
        movedIndexes = []
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.store(
            self,
            didUpdate: TrackerCategoryStoreUpdate(
                insertedIndexes: insertedIndexes ?? IndexSet(),
                deletedIndexes: deletedIndexes ?? IndexSet(),
                updatedIndexes: updatedIndexes ?? IndexSet(),
                movedIndexes: movedIndexes ?? []
            )
        )
        insertedIndexes = nil
        deletedIndexes = nil
        updatedIndexes = nil
        movedIndexes = nil
    }

    func controller(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>,
        didChange anObject: Any,
        at indexPath: IndexPath?,
        for type: NSFetchedResultsChangeType,
        newIndexPath: IndexPath?
    ) {
        switch type {
        case .insert:
            guard let newIndexPath else { fatalError() }
            insertedIndexes?.insert(newIndexPath.item)
        case .delete:
            guard let indexPath else { fatalError() }
            deletedIndexes?.insert(indexPath.item)
        case .update:
            guard let indexPath else { fatalError() }
            updatedIndexes?.insert(indexPath.item)
        case .move:
            guard let indexPath, let newIndexPath else { fatalError() }
            movedIndexes?.insert(.init(oldIndex: indexPath.item, newIndex: newIndexPath.item))
        @unknown default:
            fatalError()
        }
    }
}
