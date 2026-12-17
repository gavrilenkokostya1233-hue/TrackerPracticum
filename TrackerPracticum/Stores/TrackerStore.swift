//
//  TrackerStore.swift
//  TrackerPracticum
//
//  Created by Konstantin on 23.12.2026.
//

import CoreData
import UIKit

enum TrackerStoreError: Error {
    case decodingErrorInvalidId
    case decodingErrorInvalidName
    case decodingErrorInvalidColorHex
    case decodingErrorInvalidEmoji
    case decodingErrorInvalidSchedule
}

struct TrackerStoreUpdate {
    struct Move: Hashable {
        let oldIndexPath: IndexPath
        let newIndexPath: IndexPath
    }

    let insertedIndexPaths: [IndexPath]
    let deletedIndexPaths: [IndexPath]
    let updatedIndexPaths: [IndexPath]
    let movedIndexPaths: Set<Move>
}

protocol TrackerStoreDelegate: AnyObject {
    func store(
        _ store: TrackerStore,
        didUpdate update: TrackerStoreUpdate
    )
}

final class TrackerStore: NSObject {
    private let context: NSManagedObjectContext
    private let colorMarshalling = UIColorMarshalling()
    private var fetchedResultsController: NSFetchedResultsController<TrackerCoreData>!

    weak var delegate: TrackerStoreDelegate?

    private var insertedIndexPaths: [IndexPath]?
    private var deletedIndexPaths: [IndexPath]?
    private var updatedIndexPaths: [IndexPath]?
    private var movedIndexPaths: Set<TrackerStoreUpdate.Move>?

    override convenience init() {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        try! self.init(context: context)
    }

    init(context: NSManagedObjectContext) throws {
        self.context = context
        super.init()

        let fetchRequest = TrackerCoreData.fetchRequest()
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(keyPath: \TrackerCoreData.name, ascending: true)
        ]

        let controller = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        controller.delegate = self
        self.fetchedResultsController = controller
        try controller.performFetch()
    }

    func addNewTracker(_ tracker: Tracker, to categoryCoreData: TrackerCategoryCoreData) throws {
        let trackerCoreData = TrackerCoreData(context: context)
        trackerCoreData.id = tracker.id
        trackerCoreData.name = tracker.name
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.colorHex = colorMarshalling.serialize(tracker.color)
        trackerCoreData.schedule = serializeSchedule(tracker.schedule)
        trackerCoreData.category = categoryCoreData
        try context.save()
    }

    func tracker(from trackerCoreData: TrackerCoreData) throws -> Tracker {
        guard let id = trackerCoreData.id else {
            throw TrackerStoreError.decodingErrorInvalidId
        }
        guard let name = trackerCoreData.name else {
            throw TrackerStoreError.decodingErrorInvalidName
        }
        guard let colorHex = trackerCoreData.colorHex,
              let color = colorMarshalling.deserialize(colorHex) else {
            throw TrackerStoreError.decodingErrorInvalidColorHex
        }
        guard let emoji = trackerCoreData.emoji else {
            throw TrackerStoreError.decodingErrorInvalidEmoji
        }

        let schedule = deserializeSchedule(trackerCoreData.schedule)

        return Tracker(
            id: id,
            name: name,
            color: color,
            emoji: emoji,
            schedule: schedule
        )
    }

    private func serializeSchedule(_ schedule: [Weekday]) -> String {
        schedule.map { String($0.numberWeekday) }.joined(separator: ",")
    }

    private func deserializeSchedule(_ rawValue: String?) -> [Weekday] {
        guard let rawValue, !rawValue.isEmpty else { return [] }
        let numbers = Set(rawValue.split(separator: ",").compactMap { Int($0) })
        return Weekday.allCases.filter { numbers.contains($0.numberWeekday) }
    }
    
    func fetchTrackerCoreData(by id: UUID) throws -> TrackerCoreData? {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }
}

extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        insertedIndexPaths = []
        deletedIndexPaths = []
        updatedIndexPaths = []
        movedIndexPaths = []
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.store(
            self,
            didUpdate: TrackerStoreUpdate(
                insertedIndexPaths: insertedIndexPaths ?? [],
                deletedIndexPaths: deletedIndexPaths ?? [],
                updatedIndexPaths: updatedIndexPaths ?? [],
                movedIndexPaths: movedIndexPaths ?? []
            )
        )
        insertedIndexPaths = nil
        deletedIndexPaths = nil
        updatedIndexPaths = nil
        movedIndexPaths = nil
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
            insertedIndexPaths?.append(newIndexPath)
        case .delete:
            guard let indexPath else { fatalError() }
            deletedIndexPaths?.append(indexPath)
        case .update:
            guard let indexPath else { fatalError() }
            updatedIndexPaths?.append(indexPath)
        case .move:
            guard let indexPath, let newIndexPath else { fatalError() }
            movedIndexPaths?.insert(.init(oldIndexPath: indexPath, newIndexPath: newIndexPath))
        @unknown default:
            fatalError()
        }
    }
}
