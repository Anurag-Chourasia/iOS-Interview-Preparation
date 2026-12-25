# Architecture when a pickup order changes

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#architecture-and-solid)

A restaurant has one counter. A customer places an order, the kitchen prepares it and the cashier announces the order number. Tomorrow the restaurant adds delivery, scheduled pickup and email receipts. Which parts should change?

Start with one concrete change. A pattern earns its place when you can name the change it contains, the behavior it protects and the complexity it adds.

## Trace a single tap

**Where does a cancellation rule live?** Suppose an order can be cancelled only until cooking starts. The screen can hide a button, but the service must enforce the rule because the status may change between display and submission. On the client, keep the decision in one testable policy. Let the UI render the result.

| Approach | Trace the tap | Where it can hurt |
|---|---|---|
| MVC | A controller receives the view event, asks the model to act and updates the view | The controller can accumulate transport, policy and rendering logic |
| MVVM | The view sends an intent to a view model that exposes presentation state based on model results | A large view model can become the same bottleneck with a different name |
| VIPER | The View informs the Presenter, the Interactor applies the use case with Entities, and the Router handles navigation | A tiny text change can cross many files if boundaries are too fine |
| Clean Architecture | UI and storage adapters depend on inner use cases and domain contracts | Mechanical layers can add mapping work without separating any business decision |

**Can MVVM and Clean Architecture coexist?** Yes. A view model can translate domain results into button state while the use case defines what the domain needs from storage. Runtime calls may reach a concrete network service even though the source dependency points inward to a protocol.

**How would you choose?** For one local preference, a view and a tested model may be enough. For checkout shared across multiple screens, extract the policy and define who owns side effects. An architectural pattern organizes responsibilities at feature or system scale. A design pattern like Strategy solves a smaller recurring problem inside that organization.

## Make SOLID observable

**A formatter compiled, passed review and opened another customer's order. Which principle failed?** The type checker verified method signatures. The caller also relied on a behavioral promise that the formatted notice would preserve the input ID.

| Principle | Ask this during review | Concrete failure |
|---|---|---|
| Single responsibility | Which decision forces this type to change? | Adjusting email copy requires touching database queries |
| Open/closed | Where can a new delivery channel plug in? | Every channel adds a branch inside an otherwise stable use case |
| Liskov substitution | What must stay true for every implementation? | A replacement produces the right words with the wrong order ID |
| Interface segregation | What operations does this caller actually need? | A read-only preview must implement delete |
| Dependency inversion | Who defines the capabilities the policy relies on? | The use case constructs a specific networking SDK internally |

Try this independent Swift example. The caller supplies a lookup and a formatting policy. The lookup can miss, and the use case refuses to turn a mismatched order into a notification.

```swift
struct Pickup {
    let number: Int
}
struct Notice {
    let destination: Int
    let text: String
}
protocol PickupLookup {
    func pickup(number: Int) -> Pickup?
}
protocol Wording {
    func notice(for pickup: Pickup) -> Notice
}
struct ShortText: Wording {
    func notice(for pickup: Pickup) -> Notice {
        Notice(destination: pickup.number, text: "Collect #\(pickup.number)")
    }
}
struct MailText: Wording {
    func notice(for pickup: Pickup) -> Notice {
        Notice(destination: pickup.number, text: "Your pickup #\(pickup.number) is ready.")
    }
}
struct Announce {
    let source: any PickupLookup
    let wording: any Wording

    func prepare(_ number: Int) -> Notice? {
        guard let order = source.pickup(number: number), order.number == number else {
            return nil
        }
        let result = wording.notice(for: order)
        return result.destination == number ? result : nil
    }
}
struct Counter: PickupLookup {
    func pickup(number: Int) -> Pickup? {
        number == 42 ? Pickup(number: number) : nil
    }
}
struct Misdirected: Wording {
    func notice(for pickup: Pickup) -> Notice {
        Notice(destination: 7, text: "Ready")
    }
}
let policies: [any Wording] = [ShortText(), MailText()]
for policy in policies {
    let useCase = Announce(source: Counter(), wording: policy)
    assert(useCase.prepare(42)?.destination == 42)
    assert(useCase.prepare(7) == nil)
}
let invalid = Announce(source: Counter(), wording: Misdirected())
assert(invalid.prepare(42) == nil)
```

**Can you make the bug impossible at this boundary?** Yes. If a formatter only needs to supply text, let it return a String. The use case can build the destination directly from the verified order. The formatter could still mention the wrong number in prose, so keep wording tests. A production caller may also need distinct errors for a missing order and a broken formatter.

**Is dependency injection the same as dependency inversion?** Injection describes how a collaborator arrives. You can inject a concrete service and remain coupled to it. Inversion concerns which layer owns the abstraction. The lookup protocol here describes what the use case needs. A database adapter can conform without the use case importing the database framework.

## Assemble the feature

**Where should dependencies be created?** At a composition root such as a scene or feature factory. Pass required long-lived collaborators through the initializer. Pass per-operation inputs through a method. Use property injection where an external lifecycle creates the object, and make the unconfigured state explicit.

**How is a repository different from a network wrapper?** A repository presents domain operations. It decides how to reconcile local records with remote snapshots, what a cache miss means and how to isolate accounts. An HTTP client handles transport. Exposing every status code and persistence type through the repository forces callers to rebuild its policy.

**Should every class have a protocol?** Protocol-oriented design groups capabilities that different types can adopt. A small boundary is useful for substituting a local lookup, a service and a test double. A concrete pure value can already be easy to test. A protocol that mirrors every detail of one implementation adds another surface to maintain.

**Factory or builder?** A factory chooses and returns a ready dependency, like a counter handing out a prepared lunch. A builder accumulates optional choices and validates the final combination, like a custom meal order. Keep required inputs in an initializer so unfinished configurations are hard to use accidentally.

```swift
struct PickupPlan {
    let branch: String
    let locker: Int?
    let handToStaff: Bool
}
struct PlanBuilder {
    let branch: String
    var locker: Int?
    var handToStaff = false

    func build() -> PickupPlan? {
        guard !branch.isEmpty, (locker != nil) != handToStaff else { return nil }
        if let locker, locker < 1 { return nil }
        return PickupPlan(branch: branch, locker: locker, handToStaff: handToStaff)
    }
}
var plan = PlanBuilder(branch: "North")
plan.locker = 4
assert(plan.build()?.locker == 4)
plan.handToStaff = true
assert(plan.build() == nil)
```

**Devil's advocate** — There are only two delivery choices here. An enum with cases for locker number and staff handoff would rule out the conflicting selection entirely. Prefer that unless you genuinely have to collect incomplete inputs across steps.

**Why avoid a singleton for the current basket?** A type with a private initializer and a static shared instance can centralize one process-wide resource. It also hides dependencies when read globally. Two scenes or two signed-in accounts can accidentally share a draft. Scope ownership to the account or scene and inject it. Initialization guarantees do not serialize subsequent mutations. See the [shared instance example](swift.md#what-should-a-module-expose).

## Change one behavior

| Pattern | What changes at the restaurant | Failure to watch for |
|---|---|---|
| Adapter | A legacy printer expects bytes while the app speaks receipts. Translate at the boundary | Guessing a character encoding loses customer names |
| Decorator | Wrap an existing printer in another printer that records timing | Retrying an irreversible print can issue a second ticket |
| Strategy | Pick the pricing rule for pickup versus delivery | Moving the same branching logic into every caller defeats the separation |
| Command | Represent a request as data or an object with an execute operation | Queued work can belong to a signed-out account |
| Observer | Several screens subscribe to the same order updates | A subscription can outlive its screen or deliver a stale event |

**Can a command always be undone?** A local edit can restore its previous value. A delivered message cannot be unsent by deleting it from your model. A compensating action needs its own business rules.

```swift
struct Edit {
    let before: Int
    let after: Int
    func apply(to quantity: inout Int) -> Bool {
        guard quantity == before, after >= 0 else { return false }
        quantity = after
        return true
    }
    var inverse: Edit { Edit(before: after, after: before) }
}
var quantity = 2
let change = Edit(before: 2, after: 5)
let applied = change.apply(to: &quantity)
assert(applied && quantity == 5)
quantity = 3
let restored = change.inverse.apply(to: &quantity)
assert(!restored && quantity == 3)
```

**What if the quantity went from 5 to 3 and back to 5?** A value comparison cannot distinguish that history. Use a revision if intervening edits matter. For remote commands, coordinate idempotency and authorization with the service.

## Draw module boundaries

**Where should navigation live?** A coordinator can own a route stack, construct screens and handle events like orderSelected. A feature emits an intent with an ID. The coordinator decides whether to push, present or request sign-in. The parent retains an active child coordinator and releases it when its flow actually finishes. Interactive dismissal must end the flow too.

```mermaid
flowchart TD
    App[App composition] --> Orders[Orders feature]
    App --> Store[Storage adapter]
    Orders --> Domain[Order contracts and rules]
    Store --> Domain
    Orders --> UI[Shared UI components]
```

**How do you split a large app?** Draw the import graph before creating targets. Start with a feature that changes independently. Expose a narrow entry point and a small set of events. Hide implementation details, move shared business rules into an appropriate domain module, and keep navigation between unrelated features in the app layer. Avoid imports in both directions.

**What would justify another module?** Measure clean and incremental builds, test isolation, change frequency across teams and how often callers need internal details. Separate targets can improve isolation but add integration overhead. Pilot one extraction and keep the old entry point as a temporary adapter. If every feature still imports one giant common module, revisit the boundary before repeating the migration.

## Follow a Combine subscription

**How does an order change reach the label?** A publisher offers values and a failure type. A subscriber receives a subscription, requests demand and consumes values until completion, failure or cancellation. Operators describe how a change becomes presentation state. This is reactive programming. A single source can drive multiple derived outputs.

```swift
import Combine

let counts = PassthroughSubject<Int, Never>()
var labels: [String] = []
let subscription = counts
    .removeDuplicates()
    .map { "Items: \($0)" }
    .sink { labels.append($0) }
counts.send(1)
counts.send(1)
counts.send(2)
subscription.cancel()
counts.send(3)
assert(labels == ["Items: 1", "Items: 2"])
```

**How do I add a network request?** Construct a URLSession data task publisher. Validate the response before decoding. Deliver the final values on the main queue for UIKit and retain the cancellable for the screen's intended lifetime. The following builds a pipeline without starting a live request.

```swift
import Combine
import Foundation

struct Status: Decodable { let ready: Bool }
func fetchStatus(_ request: URLRequest, session: URLSession) -> AnyPublisher<Status, Error> {
    session.dataTaskPublisher(for: request)
        .tryMap { data, response in
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            return data
        }
        .decode(type: Status.self, decoder: JSONDecoder())
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
}
let endpoint = URL(string: "https://example.invalid/status")!
let pipeline = fetchStatus(URLRequest(url: endpoint), session: .shared)
```

**Where should error recovery go?** With a stream of refresh taps, handling an error inside the request publisher can keep the outer tap stream alive. A fallback on the entire pipeline can finish the subscription after one failure. Returning an empty order as a fallback can misrepresent an outage.

**Combine or RxSwift?** Combine exposes typed failures and demand. RxSwift Observable uses an error event and lacks the same demand protocol. Compare deployment requirements, existing expertise, operators and tests. Avoid a wholesale migration just to rename operators. Test cancellation, sharing, scheduling and replay at the boundary. Compare with [RxSwift's delivery screen](rxswift.md).

Read Apple's [Combine overview](https://developer.apple.com/documentation/combine) and [URLSession publisher guide](https://developer.apple.com/documentation/foundation/urlsession/processing_url_session_data_task_results_with_combine).

---

**Check yourself** — A new formatter returns the correct message and the wrong order ID. Which promise failed?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Localization](localization.md) · [Next · Networking](networking.md)
