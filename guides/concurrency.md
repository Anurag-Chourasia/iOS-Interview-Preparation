# Two customers and one remaining seat

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#concurrency)

Two customers see one seat. Both tap Reserve. The app uses an actor and passes Thread Sanitizer. Can both people still receive a confirmation?

Yes. A data race involves unsynchronized access to memory with at least one write. A logical race can occur even when every individual access is protected. The examples below run independently as Swift 6 scripts.

## Protect a decision

**What does actor isolation buy me?** Think of a single ticket clerk. The clerk serves one person at a time, but can start serving someone else while waiting for a manager to call back. This is **actor reentrancy**. At an await, the assumptions you made before suspension may expire.

```swift
actor Seats {
    private var remaining = 1

    func available() -> Bool { remaining > 0 }

    func claim() -> Bool {
        guard remaining > 0 else { return false }
        remaining -= 1
        return true
    }
}

let desk = Seats()
let firstSawSpace = await desk.available()
let secondSawSpace = await desk.available()
assert(firstSawSpace && secondSawSpace)
let successes = await withTaskGroup(of: Bool.self) { group in
    for _ in 0..<2 {
        group.addTask { await desk.claim() }
    }
    var count = 0
    for await won in group where won { count += 1 }
    return count
}
assert(successes == 1)
```

**Where could this still break?** Two actors on different phones have different inventories. Give the service the final reservation decision. For a local hold that requires payment, record a unique pending hold before awaiting payment. On return, validate that same hold and reconcile expiration or cancellation. Do not restore a seat twice when callbacks repeat.

**Is a lock equivalent?** A lock can protect a short synchronous critical section if every participant follows the same rule. Locking a getter and setter separately still lets two clients read the same old value. Keep the whole decision together. Avoid holding a thread-bound lock across an await.

## Know what waits

**What is Grand Central Dispatch?** Dispatch schedules submitted work on queues. A serial queue runs one submitted block at a time. A concurrent queue can overlap blocks. Except for special queues such as the main queue, code should not assume a particular thread identity.

| Submission | What the caller can assume | Common mistake |
|---|---|---|
| sync | The block has finished when the call returns | Synchronously entering the serial queue you already occupy |
| async | Submission can return before completion | Reading the result immediately |
| Barrier on a private concurrent queue | Earlier work finishes first, then the barrier runs alone, then later work proceeds | Accessing the same state outside that queue |

**Why did updating from the main queue freeze the app?** A synchronous dispatch back to the same serial queue waits for work that cannot start until the current block finishes. A cycle can also span two queues. Draw arrows from each blocked caller to the work it needs. Break the cycle with an asynchronous handoff or a single owner.

**Which quality of service should I use?** User-interactive suits short work needed for immediate interaction. User-initiated fits work the user explicitly awaits. Utility fits longer work with visible progress. Background fits deferrable maintenance. Default allows ordinary scheduling. QoS affects scheduling priorities and resource trade-offs. It cannot establish dependencies or guarantee a deadline.

**Can I wait for two existing callback APIs?** Enter a DispatchGroup before each start and leave exactly once when that operation actually finishes, including failures. Use notify to schedule the joint response. This example models the callbacks with queued blocks.

```swift
import Dispatch

func join() async -> String {
    await withCheckedContinuation { done in
        let group = DispatchGroup()
        for request in 0..<2 {
            group.enter()
            DispatchQueue.global(qos: .utility).async {
                defer { group.leave() }
                print("Callback \(request) finished")
            }
        }
        group.notify(queue: .main) {
            done.resume(returning: "Both finished")
        }
    }
}
let status = await join()
assert(status == "Both finished")
```

A group counts completion. Concurrent mutation of an array inside the callbacks still requires isolation. If a callback might fire synchronously, registering notify after all starts avoids announcing completion midway through setup.

**Can I use a semaphore to cap downloads?** A counting semaphore is a box of permits. Wait takes one or blocks a thread, and signal returns one. Blocking many workers can cause Dispatch to create extra threads, increasing memory use and scheduling costs. Blocking Swift's cooperative workers on future work can stall progress. Limit submissions instead. A lock provides mutual exclusion with an ownership discipline. Semaphore permits need not be returned by the same thread.

## Model dependencies

**Why use OperationQueue when Dispatch already schedules work?** OperationQueue is the Swift name of NSOperationQueue. An Operation gives work an identity with readiness, cancellation and completion state. A queue can limit concurrent operations and respect a dependency graph. Dispatch blocks are simpler for short work without that lifecycle.

```swift
import Foundation

func plan() {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 2
    let download = BlockOperation { print("download") }
    let decode = BlockOperation { print("decode") }
    decode.addDependency(download)
    download.cancel()
    queue.addOperations([decode, download], waitUntilFinished: true)
    assert(download.isCancelled && decode.isFinished)
}
plan()
```

**Predict the output.** The cancelled download skips its block. The decode block can still run because the prerequisite finished. A dependency says when to start, without proving success. Pass a validated result or cancel dependent work explicitly. This script waits only for demonstration. Keep blocking waits off the app's main thread.

**What happens if I cancel during execution?** Cancellation records intent. Check `isCancelled` between expensive steps and stop underlying transfers. Starting a URLSession request inside a BlockOperation and returning immediately finishes the operation too soon. An asynchronous Operation must maintain its executing and finished state, including on failure and cancellation.

## Limit the number of children

**Does async mean parallel?** An async function permits suspension. Await marks a possible suspension point. Two independent calls written as consecutive awaits can run sequentially. Use async let for a fixed number of child tasks or a task group when the work list varies.

**How do you start at most two jobs while keeping input order?** Give the kitchen two tickets. Every time a plate comes back, submit one more. Write each result in its original slot.

```swift
func quotes(_ ids: [Int], limit: Int) async throws -> [Int] {
    precondition(limit > 0)
    try Task.checkCancellation()
    return try await withThrowingTaskGroup(of: (Int, Int).self) { group in
        var result = Array(repeating: 0, count: ids.count)
        let initial = min(limit, ids.count)
        var cursor = initial
        let work: @Sendable (Int) async throws -> (Int, Int) = { i in
            try Task.checkCancellation()
            return (i, ids[i] * 2)
        }
        for i in 0..<initial {
            group.addTask { try await work(i) }
        }
        while let (index, value) = try await group.next() {
            try Task.checkCancellation()
            result[index] = value
            if cursor < ids.count {
                let i = cursor
                group.addTask { try await work(i) }
                cursor += 1
            }
        }
        return result
    }
}
let prices = try await quotes([8, 1, 4], limit: 2)
assert(prices == [16, 2, 8])
```

This uses small integers as a stand-in for work. Children return values. Only the parent mutates the result array. The completion order can differ from input order. A limit bounds outstanding children, not the number of threads or the total output size.

**How do errors leave the group?** A throwing child can surface its error when the parent consumes its result. When the error escapes the group body, remaining children are cancelled and the scope waits for them. If one child ignores cancellation, leaving the scope can take time. Catch only failures you can recover from and keep cancellation distinct from a successful empty result.

## Give UI work an owner

**What belongs on MainActor?** Keep view mutations and the state that directly drives them on the main actor. The main thread handles UI events and rendering-related work. Long synchronous work there can delay the next interaction. From another isolation domain, await a main-actor method or use MainActor.run for a short synchronous change.

```swift
@MainActor
final class ReceiptViewState {
    private var selection = 0
    private(set) var label = ""

    func select() -> Int {
        selection += 1
        label = "Loading"
        return selection
    }

    func show(_ text: String, token: Int) {
        guard selection == token else { return }
        label = text
    }
}
let screen = ReceiptViewState()
let old = screen.select()
let current = screen.select()
screen.show("Ready", token: current)
screen.show("Preparing", token: old)
assert(screen.label == "Ready")
```

**If both updates ran on MainActor, why bother with the token?** Serialization prevents overlapping writes. It cannot tell which result belongs to the current selection. Cancel irrelevant tasks to avoid wasted work and check identity at the final assignment.

**Does Task move expensive work off the UI?** A Task created in main-actor code can inherit that isolation. Task.detached does not inherit the caller's actor isolation, task-local values or priority in the same way. Both create unstructured work. Keep a handle and define who cancels it. Prefer structured children for work whose lifetime belongs to the current call. Verify executor behavior under the project's Swift isolation settings before assuming where a nonisolated async helper runs.

## Bridge one answer or many

**How do I adapt a legacy lookup?** A checked continuation hands a suspended task one return path. Resume it exactly once on every completion path. The callback may even arrive before registration returns.

```swift
enum LookupFailure: Error { case missing }
func legacy(_ id: Int, reply: (Result<String, LookupFailure>) -> Void) {
    reply(id == 42 ? .success("Found") : .failure(.missing))
}
func lookup(_ id: Int) async throws -> String {
    try await withCheckedThrowingContinuation { continuation in
        legacy(id) { result in continuation.resume(with: result) }
    }
}
let match = try await lookup(42)
assert(match == "Found")
do {
    _ = try await lookup(7)
    assertionFailure("Expected a missing record")
} catch LookupFailure.missing {}
```

**What if cancellation and completion race?** A continuation does not cancel a legacy request for you. Coordinate the cancellation handler, request registration and callback through one synchronized state. Whichever path wins takes the continuation, clears it and resumes it once. Handle cancellation before registration too. Resuming twice traps. Omitting a resume can strand the caller.

**What if a location feed calls back repeatedly?** An AsyncSequence lets the caller await successive elements. AsyncStream can adapt a producer that yields multiple values and eventually finishes. Choose a buffer policy before connecting a fast producer to a slow consumer.

```swift
let updates = AsyncStream<Int>(bufferingPolicy: .bufferingNewest(1)) { sink in
    sink.yield(8)
    sink.yield(9)
    sink.finish()
}
var seen: [Int] = []
for await revision in updates { seen.append(revision) }
assert(seen == [9])
```

Both values were produced before iteration began. Keeping only the newest full snapshot may be fine. Dropping an incremental debit would corrupt a balance. Stop the underlying observer on termination and plan how producers respond when consumers fall behind.

## Further practice

Explain how you would test a stale response without sleeps. Deliver the current reply first, then explicitly release the older reply and assert the screen stayed correct.

Read [DispatchQueue](https://developer.apple.com/documentation/dispatch/dispatchqueue), [OperationQueue](https://developer.apple.com/documentation/foundation/operationqueue), [Swift concurrency](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/) and [checked continuations](https://developer.apple.com/documentation/swift/checkedcontinuation).

---

**Check yourself** — Can two callers observe one available seat without a data race? Point to the decision that must stay together.

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Memory management](memory.md) · [Next · Objective-C runtime](runtime.md)
