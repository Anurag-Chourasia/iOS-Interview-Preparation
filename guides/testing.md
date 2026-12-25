# Prove that an old reply cannot erase a new edit

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#testing)

A customer changes the pickup note from Gate A to Gate B. The first request finishes last. The screen says “Synced” although Gate B has never reached the server. **Which test would fail before the fix and pass afterward?**

The Swift blocks in this chapter belong together in one XCTest file in a Swift 6 test target with Foundation. Run them with the test runner. The tiny production types live alongside the tests to keep the exercise self-contained.

## Make the bug deterministic

**What makes this a unit test?** We can exercise the acknowledgement rule with no screen, database, clock or server. The unit is the decision. A unit test can involve several small types when they collectively implement one behavior.

```swift
import Foundation
import XCTest

struct PendingNote {
    var revision: Int?
    mutating func confirm(_ reply: Int) {
        if revision == reply { revision = nil }
    }
}

final class PendingNoteTests: XCTestCase {
    func testOldReplyLeavesNewEditPending() {
        var note = PendingNote(revision: 2)
        note.confirm(1)
        XCTAssertEqual(note.revision, 2)
    }

    func testCurrentReplyClearsPendingEdit() {
        var note = PendingNote(revision: 2)
        note.confirm(2)
        XCTAssertNil(note.revision)
    }
}
```

**What does Arrange, Act, Assert buy us?** The first line creates the pending state. The second supplies one event. The third names what must remain true. If you remove the equality guard and always clear the revision, the first case catches it. If you remove the entire method body, the second catches it.

**How would you use TDD?** Write the stale-reply test first and observe it fail for the expected reason. Add the smallest fix, add the successful acknowledgement case and refactor with both tests passing. A red test caused by an invalid fixture tells you nothing about the intended rule.

**Black box or white box?** A black-box test checks public behavior, such as the pending indicator after an old reply. A white-box test uses internal knowledge, such as exercising both paths of a revision comparison. The same test can be selected with implementation knowledge while asserting only public behavior.

## Replace the smallest dependency

**How do I test a network request without a real service?** Inject the transport. Check the actual method and path it receives, then feed a known response into the normal parser. Keep response validation in the code under test.

```swift
struct ReceiptClient {
    let send: (URLRequest) async throws -> (Int, Data)
    enum Failure: Error { case rejected }
    struct Reply: Decodable { let revision: Int }

    func fetch(id: Int) async throws -> Int {
        let base = URL(string: "https://example.invalid")!
        var request = URLRequest(url: base.appendingPathComponent("notes/\(id)"))
        request.httpMethod = "GET"
        let (status, bytes) = try await send(request)
        guard status == 200 else { throw Failure.rejected }
        return try JSONDecoder().decode(Reply.self, from: bytes).revision
    }
}

final class ReceiptClientTests: XCTestCase {
    func testReadsRevisionFromExpectedPath() async throws {
        let client = ReceiptClient { request in
            XCTAssertEqual(request.httpMethod, "GET")
            XCTAssertEqual(request.url?.path, "/notes/42")
            return (200, Data(#"{"revision":2}"#.utf8))
        }
        let result = try await client.fetch(id: 42)
        XCTAssertEqual(result, 2)
    }

    func testRefusalIsHandledBeforeDecoding() async throws {
        let client = ReceiptClient { _ in (403, Data()) }
        do {
            _ = try await client.fetch(id: 42)
            XCTFail("A refused request must fail")
        } catch ReceiptClient.Failure.rejected {}
    }
}
```

**Which kind of double did we use?** A stub returns canned data. A spy records calls for later inspection. A mock checks expected interactions, such as sending one confirmation. A fake implements a working simplification, such as an in-memory store. A dummy fills an unused parameter. The first closure supplies a stub response and verifies request details. A double can serve more than one role.

**What can still fail?** This test never exercises URLSession or a real server contract. Add a controlled integration test through a custom URLProtocol in a dedicated session when you need to verify request handling. Keep a separate contract check for the service. Avoid over-specifying incidental call order.

## Control time and completion

**Should I sleep for a second?** A sleep guesses when something happened. A completion signal observes it. Await native async functions directly. For a callback, fulfill an expectation at the event that matters and use a timeout to bound the failure.

```swift
final class CallbackTests: XCTestCase {
    func testReceiptCallback() {
        let delivered = expectation(description: "Receipt callback")
        delivered.assertForOverFulfill = true
        DispatchQueue.global().async {
            delivered.fulfill()
        }
        wait(for: [delivered], timeout: 2)
    }
}
```

**What does this prove?** The demonstrator checks delivery within the timeout. It does not establish a universal upper bound or rule out a second callback after the test ends. In an async XCTest method use asynchronous fulfillment instead of blocking. To reproduce the opening bug, hold both completions in a controlled fake and invoke them in reverse order.

**How do you test retries without waiting minutes?** Inject a clock or a delay closure. Advance it to just before the deadline and assert no second call. Advance to the deadline and assert exactly one retry. Cancel before advancing again. Verify no further request starts.

## Check the storage boundary

**Why did the unit suite pass while relaunch lost data?** Two contexts in memory are still one process. A disk integration test should save, close the store and build a separate reader from the same URL. This example uses a unique temporary SQLite store and no shared app container.

```swift
import CoreData

final class ReopenTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let directory { try FileManager.default.removeItem(at: directory) }
    }

    private func visit(write: Bool) throws -> [String] {
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = "Note"
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        let field = NSAttributeDescription()
        field.name = "gate"
        field.attributeType = .stringAttributeType
        entity.properties = [field]
        model.entities = [entity]
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
        let store = try coordinator.addPersistentStore(
            ofType: NSSQLiteStoreType, configurationName: nil,
            at: directory.appendingPathComponent("notes.sqlite"))
        let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        let values = try context.performAndWait {
            if write {
                let note = NSEntityDescription.insertNewObject(forEntityName: "Note", into: context)
                note.setValue("Gate B", forKey: "gate")
                try context.save()
            }
            let request = NSFetchRequest<NSManagedObject>(entityName: "Note")
            return try context.fetch(request).compactMap { $0.value(forKey: "gate") as? String }
        }
        try coordinator.remove(store)
        return values
    }

    func testSavedNoteSurvivesReopening() throws {
        _ = try visit(write: true)
        XCTAssertEqual(try visit(write: false), ["Gate B"])
    }
}
```

**Why a fresh directory for each test?** SQLite can have companion files. Isolating the entire directory lets parallel runs use independent state. Setup creates the fixture and teardown releases resources even when an assertion fails. Use synthetic data, fixed dates and stable IDs. Test upgrades with old store versions as well. Reopening a clean store cannot prove crash recovery or migration correctness.

## Check what the customer sees

**How would I write an XCUITest?** In a UI test target, create XCUIApplication, supply launch arguments that the app understands for an isolated fixture and launch. Locate the note field using a stable identifier such as `pickup.note`. Wait for existence, check that it can receive input, edit the note, tap Save, then assert the pending indication and the restored value on relaunch.

**Is an accessibility identifier enough?** It gives automation a stable locator across translations. It cannot replace the spoken label, value or hint. Verify the actual VoiceOver output and focus order separately.

**Where should I test a UIKit controller?** Inject its collaborators, create the controller on the main actor, call loadViewIfNeeded and deliver a known state. Check the resulting content. Use an actual window or a UI test for appearance transitions, keyboard behavior and hit testing.

**What about SwiftUI?** Unit-test state transitions separately. A hosting controller can render a constrained view for a snapshot. [ViewInspector](https://github.com/nalexn/ViewInspector) is a third-party library for inspecting SwiftUI structures. Weigh framework coupling against the value of an internal assertion. A UI test is more appropriate when the contract is a user's complete action.

**Snapshot or end-to-end?** A snapshot compares a rendering against an approved reference. Pin device, text size, locale, OS and content. Review diffs before accepting a new baseline. An end-to-end test exercises the app through the actual participating services in an isolated environment. A screenshot can pass while Save writes nothing. A functional test can pass while the price is clipped.

## Decide what should block a release

**Is 100% line coverage enough?** A test can execute the guard with only a matching revision. Enable coverage for the relevant targets in the scheme or test plan and inspect uncovered paths in the result bundle. Then deliberately break the rule. If the suite stays green, coverage concealed a missing assertion.

**How do you measure performance?** Use an XCTest measure block around repeatable work. Keep fixture setup outside the interval. Select elapsed time, CPU or memory metrics based on the failure, use a representative device and compare distributions under similar conditions. Debug builds and a busy shared simulator can distort small regressions.

**What goes into continuous integration?** On each pull request build the relevant targets and run fast logic and integration checks. Run a focused UI smoke flow and preserve failure evidence without leaking customer data. Schedule broader device, localization and performance runs. Track flaky tests with an owner and a reproduction path. Repeating a failing test until it passes makes the history harder to trust.

**Why automate at all?** A deterministic regression test can challenge the same assumption after every change. Reserve exploratory work for unexpected interactions, usability and new risks. The right portfolio depends on the cost of a missed failure and how quickly a failure can be diagnosed.

References include [XCTest](https://developer.apple.com/documentation/xctest), [XCUIAutomation](https://developer.apple.com/documentation/xcuiautomation) and the [persistence exercise](persistence.md#understand-the-stack).

---

**Check yourself** — Which two tests would detect both clearing every pending edit and never clearing one?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · RxSwift](rxswift.md) · [Next · Debugging](debugging.md)
