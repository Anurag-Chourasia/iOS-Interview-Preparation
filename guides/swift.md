# Swift through a checkout bug

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#swift-fundamentals)

The customer taps **Save for later**, changes the basket, then opens the saved order. Somehow the old order changed too. Before reaching for a design pattern, draw two boxes and ask what each box owns.

Run each Swift block independently in Swift 6. Predict which assertion would fail if you changed one declaration.

## Does a copy freeze everything?

**If I use a struct and declare it with `let`, how can the saved order change?** Assignment copies a struct's value. If one field holds a reference, copying that field gives you a second reference to the same instance. Imagine photocopying a restaurant menu with a QR code. Both copies still point at the same live page.

```swift
final class Address {
    var street = "Oak Road"
}

struct Basket {
    var items = ["Tea"]
    let destination = Address()
    mutating func add(_ name: String) { items.append(name) }
}

let saved = Basket()
var draft = saved
draft.add("Cake")
draft.destination.street = "Lake Road"
assert(saved.items == ["Tea"])
assert(saved.destination === draft.destination)
assert(saved.destination.street == "Lake Road")
```

**Which line would the compiler reject?** Calling `saved.add("Cake")` requires write access to the whole value. A struct method marked `mutating` may change stored state or replace `self`. The `let` reference to the address prevents replacing the address through that field. It still permits changes to the object's variable properties.

**Was the array copied at assignment?** Swift arrays can share backing storage until a write requires independent storage. That optimization is copy-on-write. The observable guarantee is that editing the array in one basket leaves the other array unchanged. An array of class instances can still share its elements.

**How would you fix the receipt?** Store the confirmed street as a string in the receipt. Keep a shared class for a live address book if edits should propagate. Choose a class for shared identity or inheritance and a struct for an independent value. Neither choice alone establishes thread safety.

## What does missing mean?

**Is a missing delivery fee the same as free delivery?** An `Int?` can hold an integer or no integer. Zero is a known price. If the quote is pending, replacing nil with zero makes a promise you cannot keep.

```swift
func total(subtotal: Int, fee: Int?) -> Int? {
    guard let fee else { return nil }
    return subtotal + fee
}
assert(total(subtotal: 600, fee: nil) == nil)
assert(total(subtotal: 600, fee: 0) == 600)
```

**When does an optional stop being enough?** Suppose nil could mean loading, outside the delivery zone or a failed request. Each state needs a different action. Model those states with an enum. Use optional chaining for a genuinely optional field and `??` only when the fallback is valid. Force-unwrapping a missing quote traps. This example assumes bounded amounts in the same currency and minor unit.

## Who keeps the screen alive?

**Why does a dismissed checkout still receive callbacks?** ARC keeps a class instance alive while strong references remain. A screen can own a stored closure that in turn captures the screen strongly. Neither releases its last strong reference. Draw the arrows, including the closure.

```swift
final class Checkout {
    var refresh: (() -> Void)?
    var count = 0

    func subscribe() {
        refresh = { [weak self] in self?.count += 1 }
    }
}

func exercise() {
    var screen: Checkout? = Checkout()
    let isAlive = { [weak screen] in screen != nil }
    screen?.subscribe()
    let lateCallback = screen?.refresh
    lateCallback?()
    assert(screen?.count == 1)
    screen = nil
    assert(!isAlive())
    lateCallback?()
}
exercise()
```

**What happens if you remove the capture list and use `self.count += 1`?** The screen remains alive. Even once the local callback disappears, the stored closure and screen retain each other. Weak references become nil when their target deallocates. An ordinary unowned reference also avoids retaining the target, but reading it after deallocation traps. Use it only when the lifetime relationship is guaranteed.

**Is every closure escaping?** A closure packages behavior with captured context. A function can call a closure parameter before returning, as in a synchronous validation pass. Mark a closure parameter `@escaping` when the function may store it or hand it off for later execution. Escaping says the closure may outlive the call. It says nothing about which thread runs it.

**Should I capture weakly everywhere?** A receipt writer may need to finish even after the screen disappears. Capture the writer and an immutable receipt directly. Making the entire operation depend on a weak screen can silently drop work.

## Which implementation runs?

**A formatter works in isolation. Why does a generic caller print a different label?** Find the protocol requirements. A method declared only in an extension can be shadowed on a concrete type. A generic caller constrained only by the protocol resolves that extension method using the static constraint.

```swift
protocol Ticket {
    associatedtype ID
    var id: ID { get }
    func title() -> String
}
extension Ticket {
    func title() -> String { "Default" }
    func badge() -> String { "Standard" }
}
struct Pickup: Ticket {
    let id: Int
    func title() -> String { "Pickup" }
    func badge() -> String { "Express" }
}
func printLine<T: Ticket>(_ ticket: T) -> String {
    ticket.title() + " / " + ticket.badge()
}
let ticket = Pickup(id: 42)
assert(ticket.badge() == "Express")
assert(printLine(ticket) == "Pickup / Standard")
```

**How do you repair it?** Add `func badge() -> String` to the protocol and retain the default implementation. The conformance now supplies the concrete badge through a requirement. Change the expected line to “Pickup / Express” and test again. Optimizations can specialize calls while preserving these semantics.

**When do I need a base class?** Protocols define capabilities that structs, enums and classes can adopt. Extensions share implementations. A class hierarchy can share stored state and override behavior. Use a protocol when unrelated types need the same capability. A base class makes sense when the types genuinely share identity, lifecycle and implementation.

**What about `static` and `class`?** Both can declare type methods on a class. A subclass can override a `class func`. A `static func` is final. Making a type method overridable is a promise to support substitution.

## Which type information matters?

**Why keep an associated type?** Each conformer chooses a concrete type for a role, such as Ticket.ID. A generic parameter lets the caller preserve relationships. A function returning `T.ID` can return an integer for Pickup and a string for another ticket type without a runtime cast.

**How do I put different ticket types into a single list?** An existential such as `any Ticket` stores different conformers behind a common interface. If the list needs only one operation, a custom type eraser can capture just that operation. The following wrapper deliberately forgets the identifier type.

```swift
struct AnyLabel {
    private let render: () -> String
    init<Value>(_ value: Value, format: @escaping (Value) -> String) {
        render = { format(value) }
    }
    func text() -> String { render() }
}
let labels = [AnyLabel(42) { "#\($0)" }, AnyLabel("Tea") { $0.uppercased() }]
assert(labels.map { $0.text() } == ["#42", "TEA"])
```

**What did we lose?** Code receiving AnyLabel cannot recover an original ID through its public interface. If another step must compare two IDs of the same type, keep the generic relationship until after that step. A stored closure can also keep a captured class instance alive.

**Can the compiler stop me passing a driver ID as an order ID?** Use a phantom type parameter. A courier sees two numbered envelopes. The type system can read the department printed on each one.

```swift
enum Driver {}
enum Order {}
struct ID<Kind>: Equatable {
    let raw: Int
}
func receipt(for id: ID<Order>) -> String { "Order \(id.raw)" }
let driver = ID<Driver>(raw: 7)
let order = ID<Order>(raw: 7)
assert(receipt(for: order) == "Order 7")
// receipt(for: driver) would fail to compile.
```

The marker occupies no stored field. A decoder can still put the wrong raw number into the right wrapper. Validate the boundary where untyped data enters the system.

## How should failures travel?

**When would you choose throws, rethrows or Result?** Throw when the operation itself can fail. Use `rethrows` for a higher-order function whose errors depend on a throwing function argument. A nonthrowing argument then needs no `try`. Store a `Result` when a downstream step must inspect or forward the outcome later.

```swift
enum Issue: Error { case expired }

func applyFee(_ amount: Int, transform: (Int) throws -> Int) rethrows -> Int {
    try transform(amount)
}
let normal = applyFee(40) { $0 + 2 }
assert(normal == 42)

func audit() -> [String] {
    var events: [String] = []
    let quote = Result<Int, Error> {
        defer { events.append("closed") }
        return try applyFee(40) { _ in throw Issue.expired }
    }
    do {
        _ = try quote.get()
    } catch Issue.expired {
        events.append("refresh")
    } catch {
        events.append("unexpected")
    }
    return events
}
assert(audit() == ["closed", "refresh"])
```

**Why does cleanup happen first?** A reached `defer` runs when its enclosing scope exits, including an early return or thrown error. Multiple defers run in reverse registration order. Here the closure exits before the caller reads the stored result. A defer cannot guarantee cleanup after process termination. Using `try?` here would erase the reason the quote failed.

## When does a property change?

**A subtotal stays at yesterday's price. What would you inspect?** Stored properties hold data. A computed getter derives a value on access. A lazy stored property postpones its initial calculation until first access, then keeps that value. A lazy subtotal can turn into a stale receipt.

```swift
@propertyWrapper
struct Nonnegative {
    private var value: Int
    init(wrappedValue: Int) { value = max(0, wrappedValue) }
    var wrappedValue: Int {
        get { value }
        set { value = max(0, newValue) }
    }
}
struct Cart {
    @Nonnegative var count = 1
    var price = 10 {
        willSet { lastChange = [price, newValue] }
        didSet { edits += 1 }
    }
    var lastChange: [Int] = []
    var edits = 0
    var total: Int { price * count }
    lazy var firstTotal = total
}
var cart = Cart()
let initial = cart.firstTotal
cart.price = 15
cart.price = 15
assert(cart.lastChange == [15, 15] && cart.edits == 2)
assert(cart.firstTotal == initial && cart.total == 15)
cart.count = -1
assert(cart.total == 0)
```

**Why two edits?** Observers run on assignment even when the value compares equal. `willSet` can inspect the incoming value and `didSet` can inspect `oldValue`. Guard equality if repeated assignments should be ignored. A property wrapper centralizes a storage policy. Clamping is reasonable for a UI stepper, but silently correcting invalid purchase quantities can conceal an upstream error.

**Can two threads safely initialize the same lazy instance property?** Swift does not guarantee single initialization under simultaneous first access. Isolate access or synchronize it. A lazy property is a cache only when its invalidation rules fit the problem.

## What should a module expose?

**A partner can call my API but cannot subclass the type. Why?** For declarations where each level applies, start with the smallest boundary that needs access.

| Level | Boundary |
|---|---|
| private | Enclosing declaration and its extensions in the same file |
| fileprivate | Source file |
| internal | Module, and the usual default |
| package | Modules in the same Swift package with the same package identity |
| public | Importing modules can use the declaration |
| open | External subclassing of classes or overriding eligible class members |

A public struct's synthesized memberwise initializer is not automatically public. Declare an explicit public initializer if clients should construct values. Expose read access with a narrower setter when callers may inspect state but should not mutate it directly.

**Would one shared formatter solve inconsistent output?** A singleton offers a shared instance. Restrict construction if one instance is part of the contract. Here a type-level constant holds an immutable, concurrency-safe object. Shared mutable state would still need isolation.

```swift
final class NumberLabel: Sendable {
    static let shared = NumberLabel()
    private init() {}
    func label(_ id: Int) -> String { "#\(id)" }
}
assert(NumberLabel.shared === NumberLabel.shared)
```

This formatter has no mutable state or expensive setup, so a plain function would also work. If format depends on the active account, inject the policy into the screen. Global configuration can leak across account switches and tests.

**When would you invent an operator?** Declare its fixity and precedence, then implement it for the types that own the meaning. Here the left-hand value supplies defaults and the right-hand value overrides them.

```swift
infix operator <+>: AdditionPrecedence
struct Preferences {
    var pickup: Bool?
    static func <+> (lhs: Self, rhs: Self) -> Self {
        Self(pickup: rhs.pickup ?? lhs.pickup)
    }
}
let defaults = Preferences(pickup: true)
let override = Preferences(pickup: false)
assert((defaults <+> override).pickup == false)
assert((override <+> defaults).pickup == true)
```

Reverse the operands. If a reviewer needs to open the implementation to know which value wins, prefer a named method like `applyingOverrides`. This deliberately asymmetric example makes that cost visible.

## Practice

Rebuild the saved order so that editing the address book leaves old receipts untouched. Add a test that changes the same address twice. Then ask which screen, if any, should continue showing live edits.

Check the Swift language guide on [ownership](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/), [properties](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/properties/), [protocols](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/protocols/) and [access control](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/accesscontrol/).

---

**Check yourself** — If a struct contains a class, which edits are visible in both copies?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Start here](../ROADMAP.md) · [Next · Memory management](memory.md)
