# The draft that vanished offline

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#persistence)

A customer edits a pickup note underground. The screen says “Saved”. They kill the app, reopen it offline and see yesterday's note. Ask **what event earned the word saved?** A label update, a durable local write and a server acknowledgement are three different events.

## Choose the smallest durable home

Imagine a kitchen. The whiteboard holds today's shortcuts, a receipt book preserves commitments and a locked drawer holds keys. Storing everything on the whiteboard makes the first implementation wonderfully simple. Then somebody wipes it.

| Data | Starting point | What can go wrong |
|---|---|---|
| Last selected sort order | UserDefaults with a registered default | A missing key read as false may look like an explicit choice |
| Editable order history | A database or a versioned file in Application Support | A successful write still needs account separation and recovery |
| Exported receipt the user manages | Documents | Private internal bookkeeping can accidentally become user-facing |
| Downloaded previews | Library/Caches or a memory cache | Both must tolerate eviction |
| Temporary export in progress | A unique temporary directory | Clean it up and expect interruption |
| Refresh credential | Keychain with an appropriate accessibility policy | A locked device may legitimately prevent access |

**Why avoid a giant defaults dictionary?** Defaults are for preferences. A multi-record update needs consistency, query support and explicit failure handling. Defaults also provide no appropriate secret-storage boundary. Register fallback preferences at launch, read through typed accessors and persist changes only when the user makes a selection.

```swift
import Foundation

func preferenceDemo() {
    let suite = "Study-" + UUID().uuidString
    guard let defaults = UserDefaults(suiteName: suite) else {
        preconditionFailure("Missing test domain")
    }
    defer { defaults.removePersistentDomain(forName: suite) }
    let key = "compactRows"
    defaults.register(defaults: [key: true])
    assert(defaults.bool(forKey: key))
    defaults.set(false, forKey: key)
    assert(!defaults.bool(forKey: key))
    defaults.removeObject(forKey: key)
    assert(defaults.bool(forKey: key))
}
preferenceDemo()
```

**How do you save a small document?** Resolve the directory using FileManager, create missing directories, encode a version and write atomically. This independent exercise uses a fresh temporary directory so it leaves no saved order.

```swift
import Foundation

struct Note: Codable, Equatable {
    let version: Int
    let text: String
}
func roundTrip() throws {
    let fm = FileManager.default
    let folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try fm.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? fm.removeItem(at: folder) }
    let url = folder.appendingPathComponent("note.json")
    let original = Note(version: 1, text: "Use side entrance")
    try JSONEncoder().encode(original).write(to: url, options: .atomic)
    let restored = try JSONDecoder().decode(Note.self, from: Data(contentsOf: url))
    assert(restored == original)
}
try roundTrip()
```

Atomic replacement helps avoid a half-written file. Two writers can still overwrite one another. Serialize modifications, surface disk errors and keep synchronous I/O off the UI path. Choose file protection based on when the app must read the file. If content needs separate encryption, use authenticated encryption from a supported library, protect its keys separately and design recovery before deployment. See [security](security.md#decide-what-a-lock-protects).

## Understand the stack

**Is Core Data just SQLite with Swift names?** Core Data manages an object graph, identity, change tracking and persistence. SQLite is a relational engine that can back a Core Data store or serve a direct SQL client. Never edit the private schema of a Core Data store yourself.

- The model describes entities, attributes and relationships.
- A persistent store coordinator connects the model to one or more stores.
- A context is a working copy with its own registered objects and pending changes.
- NSPersistentContainer assembles these parts. Configure descriptions before loading stores and wait for successful loading before using them.

**When would direct SQLite help?** If the team needs specific SQL joins, indexes or transaction control, open the database, version the schema, prepare statements, bind values, check step results, finalize statements and close the connection. Group related writes in a transaction. Own the migration and concurrency strategy too.

**What about Realm?** Realm uses its own object database and model APIs. Evaluate object lifetime, observation, supported platforms, schema migration, library maintenance and the cost of exporting data. Test the exact library version with realistic writes and reads. A local database choice alone does not solve cross-device synchronization.

**What does a save actually do?** A child context pushes changes into its parent. If that parent uses a persistent store coordinator, the parent still has to save. The following experiment uses an in-memory store and two independent contexts on the main queue. It proves visibility after a save, without claiming crash durability.

```swift
import CoreData

let model = NSManagedObjectModel()
let entity = NSEntityDescription()
entity.name = "Draft"
entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
let note = NSAttributeDescription()
note.name = "note"
note.attributeType = .stringAttributeType
entity.properties = [note]
model.entities = [entity]

let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
_ = try coordinator.addPersistentStore(ofType: NSInMemoryStoreType,
                                       configurationName: nil, at: nil)
let writer = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
let reader = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
writer.persistentStoreCoordinator = coordinator
reader.persistentStoreCoordinator = coordinator
let draft = NSManagedObject(entity: entity, insertInto: writer)
draft.setValue("Side entrance", forKey: "note")
let request = NSFetchRequest<NSManagedObject>(entityName: "Draft")
let before = try reader.count(for: request)
try writer.save()
let after = try reader.count(for: request)
assert(before == 0 && after == 1)
let copy = try reader.existingObject(with: draft.objectID)
assert(copy !== draft && copy.objectID == draft.objectID)
```

**Why two different objects?** The contexts represent the same record with separate managed instances. Use the view context on its main queue and a private context through perform or performBackgroundTask. Save first and pass a permanent object ID across queues. Resolve it on the destination context and handle deletion. A permanent ID by itself does not publish an unsaved insert. Arrange for change merging when another context already holds stale values.

## Load only what the screen needs

**A list of 50 orders makes hundreds of reads. Why?** A relationship can be represented by a fault that loads values on demand. Reading every restaurant's address during rendering can trigger repeated work. Prefetch a small related object when every row uses it. Avoid fetching every attachment just because it is reachable.

**What relationship would you model?** Give Order a to-many collection of lines and each line an inverse to-one order. A cascade rule might suit owned lines when their order is deleted. Cascading through a shared restaurant could erase data other orders need. Test the inverse and delete rules explicitly.

**Should I replace NSFetchRequest with NSBatchFetchRequest?** That second name is a misleading premise. Set fetchBatchSize on an NSFetchRequest to control how results are materialized. Use fetchLimit to cap returned results. Batch inserts, updates and deletes are separate operations.

```swift
import CoreData

let request = NSFetchRequest<NSManagedObject>(entityName: "Order")
request.sortDescriptors = [
    NSSortDescriptor(key: "createdAt", ascending: false),
    NSSortDescriptor(key: "orderID", ascending: true)
]
request.fetchLimit = 50
request.fetchBatchSize = 10
assert(request.fetchLimit == 50 && request.fetchBatchSize == 10)
```

This constructs a request. Executing it requires a model with those fields. A batch size of ten does not guarantee exactly five SQL statements. Profile fetches. For a changing list, prefer a stable cursor based on the complete sort key over a shifting offset.

**What about a bulk delete?** A store-level batch operation can bypass the managed instances already on screen. With a compatible store, request affected object IDs and merge changes into relevant contexts or refetch deliberately. For ordinary imports, process bounded batches and release working objects only after a successful save.

## Survive a version change

**A new release splits pickup instructions into a door and a note. Will automatic migration infer the split?** The framework may infer a compatible schema change, such as adding an optional field or a rename with a renaming identifier. It cannot invent the business rule for parsing a free-form address.

1. Keep the old model version and create the destination version. Try migration on copies of real-shaped, synthetic old stores.
2. Add compatible fields first. Transform in bounded, restartable steps, retaining the original whenever interpretation is ambiguous.
3. Verify counts, relationships, account boundaries and a sample of actual values. Exercise low storage and interruption.
4. Remove obsolete fields only after the supported migration paths and rollback strategy are proven.

**What if opening fails?** Preserve the original store and report a recoverable failure. Deleting a rebuildable cache may be reasonable. Deleting unsynchronized orders to make launch green loses customer work. A rollback build may be unable to open a newer schema.

## Synchronize without losing a draft

**How do I save offline?** In one local transaction, update the displayed draft and persist an outbox entry with account, operation ID, base revision and intended change. Show “Saved on this device”. Retry that same ID after reconnecting. Clear it only when the matching acknowledgement is durably recorded.

```swift
struct Edit {
    let id: Int
    let note: String
}
struct DraftState {
    var pending: Edit?
    mutating func acknowledge(_ id: Int) {
        if pending?.id == id { pending = nil }
    }
}
var state = DraftState(pending: Edit(id: 1, note: "Gate A"))
state.pending = Edit(id: 2, note: "Gate B")
state.acknowledge(1)
assert(state.pending?.note == "Gate B")
state.acknowledge(2)
assert(state.pending == nil)
```

This models one replaceable draft. An order submission needs a durable operation history and server deduplication. Collapsing two independent purchases into the newest one would be wrong.

**Two devices edit the same field. Who wins?** Compare server revisions and detect conflicting base versions. Merge independent fields if permitted. For conflicting instructions ask the user or apply an explicit domain rule. Device clocks can disagree. Model deletions so a stale device cannot resurrect a deleted order.

**Where does CloudKit fit?** Configure an iCloud container, choose an appropriate database scope and give records stable identities. Direct CloudKit clients can track changes and handle conflicts. NSPersistentCloudKitContainer can mirror compatible Core Data stores. Treat remote delivery as eventual, handle unavailable accounts and reconcile after reconnecting. An iCloud mirror alone cannot authorize a restaurant to accept an order.

**Why keep both memory and disk caches?** A memory hit avoids disk and decoding work. A disk cache can survive process termination, subject to eviction. Include account, revision and representation in keys. Invalidate on sign-out, bound cost and treat a miss as ordinary. Preserve the outbox outside both cache layers.

Read Apple's [persistent container](https://developer.apple.com/documentation/coredata/nspersistentcontainer), [fetch batching](https://developer.apple.com/documentation/coredata/nsfetchrequest/fetchbatchsize), [background contexts](https://developer.apple.com/documentation/coredata/using-core-data-in-the-background), [migration](https://developer.apple.com/documentation/coredata/migrating-your-data-model-automatically) and [CloudKit mirroring](https://developer.apple.com/documentation/coredata/mirroring-a-core-data-store-with-cloudkit) guides.

---

**Check yourself** — A saved draft disappears after relaunch. What would a second context prove, and what requires reopening the store?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Networking](networking.md) · [Next · Notifications](notifications.md)
