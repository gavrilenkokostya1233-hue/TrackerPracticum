//
//  TrackerRecordStore.swift
//  TrackerPracticum
//
//  Created by Konstantin on 23.12.2026.
//

import CoreData
import UIKit

enum TrackerRecordStoreError: Error {
    case decodingErrorInvalidTrackerId
    case decodingErrorInvalidDate
}

struct TrackerRecordStoreUpdate {
    struct Move: Hashable {
        let oldIndex: Int
        let newIndex: Int
    }

    let insertedIndexes: IndexSet
    let deletedIndexes: IndexSet
    let updatedIndexes: IndexSet
    let movedIndexes: Set<Move>
}

protocol TrackerRecordStoreDelegate: AnyObject {
    func store(
        _ store: TrackerRecordStore,
        didUpdate update: TrackerRecordStoreUpdate
    )
}

final class TrackerRecordStore: NSObject {
    private let context: NSManagedObjectContext
    private var fetchedResultsController: NSFetchedResultsController<TrackerRecordCoreData>!

    weak var delegate: TrackerRecordStoreDelegate?

    private var insertedIndexes: IndexSet?
    private var deletedIndexes: IndexSet?
    private var updatedIndexes: IndexSet?
    private var movedIndexes: Set<TrackerRecordStoreUpdate.Move>?

    override convenience init() {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        try! self.init(context: context)
    }

    init(context: NSManagedObjectContext) throws {
        self.context = context
        super.init()

        let fetchRequest = TrackerRecordCoreData.fetchRequest()
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(keyPath: \TrackerRecordCoreData.date, ascending: true)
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

    func addRecord(_ record: TrackerRecord, trackerCoreData: TrackerCoreData? = nil) throws {
        let recordCoreData = TrackerRecordCoreData(context: context)
        recordCoreData.trackerId = record.trackerId
        recordCoreData.date = record.date
        recordCoreData.tracker = trackerCoreData
        try context.save()
    }

    func record(from recordCoreData: TrackerRecordCoreData) throws -> TrackerRecord {
        let trackerId = recordCoreData.trackerId ?? recordCoreData.tracker?.id
        guard let trackerId else {
            throw TrackerRecordStoreError.decodingErrorInvalidTrackerId
        }
        guard let date = recordCoreData.date else {
            throw TrackerRecordStoreError.decodingErrorInvalidDate
        }

        return TrackerRecord(
            trackerId: trackerId,
            date: date
        )
    }
    
    func fetchRecords() throws -> [TrackerRecord] {
        let objects = fetchedResultsController.fetchedObjects ?? []
        return try objects.map { try record(from: $0) }
    }

    func removeRecord(_ record: TrackerRecord) throws {
        let request = TrackerRecordCoreData.fetchRequest()
        request.predicate = NSPredicate(
            format: "trackerId == %@ OR tracker.id == %@",
            record.trackerId as CVarArg,
            record.trackerId as CVarArg
        )

        let candidates = try context.fetch(request)
        let calendar = Calendar.current
        for object in candidates {
            if let date = object.date, calendar.isDate(date, inSameDayAs: record.date) {
                context.delete(object)
            }
        }

        if context.hasChanges {
            try context.save()
        }
    }
}

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        insertedIndexes = IndexSet()
        deletedIndexes = IndexSet()
        updatedIndexes = IndexSet()
        movedIndexes = []
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.store(
            self,
            didUpdate: TrackerRecordStoreUpdate(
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
