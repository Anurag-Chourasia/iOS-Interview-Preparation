# Objective-C runtime through a missing update

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#objective-c-runtime)

A Swift checkout screen wraps an older Objective-C model. The debugger shows the new quantity, but the observation callback never fires. Before changing the UI, establish how that property is exposed, written and observed.

## Trace the message

**What does the runtime do?** Objective-C maintains class metadata, method tables and facilities for object creation and message dispatch. Think of a hotel switchboard. The caller asks for a service by name. The receiver's class determines where that request goes.

**Which pieces are involved?** A selector identifies a method name, including colons for arguments. A Method describes a registered method. An IMP is a pointer to the implementing function, whose hidden inputs include the receiver and selector. The selector alone does not encode a safe calling signature.

```swift
import Foundation
import ObjectiveC

final class Counter: NSObject {
    @objc dynamic func total() -> Int { 42 }
    @objc class func currency() -> String { "GBP" }
}
let counter = Counter()
let instanceSelector = #selector(Counter.total)
let typeSelector = #selector(Counter.currency)
assert(counter.responds(to: instanceSelector))
assert(class_getInstanceMethod(Counter.self, instanceSelector) != nil)
assert(class_getClassMethod(Counter.self, typeSelector) != nil)
assert(!counter.responds(to: typeSelector))
```

**Why two lookup functions?** Instance behavior belongs to the class. A class object receives class messages through its metaclass. Both lookups can find inherited behavior. For introspection, compare the dynamic class, supported selectors and registered methods. A list copied directly from one class does not enumerate every inherited method. Release copied runtime lists according to their API contract.

**Can I just perform a selector?** respondsToSelector checks whether the receiver reports support. It cannot verify argument types or business semantics. The simple performSelector family supports limited object-shaped calls. The integer result above is a reason to call the typed method directly. Objective-C NSInvocation represents a message with a method signature, target, arguments and return storage. It is useful in legacy forwarding code and unavailable as a general Swift invocation API.

## Observe the write

**KVC or KVO?** Key-value coding accesses a property by key. Key-value observing subscribes to changes. Reading a changed value proves the write happened. It says nothing about which notification mechanism ran.

```swift
import Foundation

final class Line: NSObject {
    @objc dynamic var quantity = 1
}

func observeLine() {
    let line = Line()
    var changes: [Int] = []
    let token = line.observe(\.quantity, options: [.new]) { _, change in
        if let value = change.newValue { changes.append(value) }
    }
    line.setValue(3, forKey: "quantity")
    token.invalidate()
    line.quantity = 5
    assert(changes == [3] && line.quantity == 5)
}
observeLine()
```

**What would you inspect first?** Confirm you observed the same instance, kept the token alive and used a KVO-compliant property. Direct backing-field mutation can bypass automatic notifications. A bad string key can raise an Objective-C exception. Prefer typed key paths when possible. Coordinate UI delivery explicitly when writes happen away from the main actor.

## Add behavior carefully

**How does dynamic resolution work?** When normal lookup cannot supply a method, a class can implement resolveInstanceMethod: or resolveClassMethod: and register a compatible implementation with class_addMethod. Class methods belong on the metaclass. The implementation and type encoding must agree. If resolution fails, forwarding can handle the message before an unrecognized-selector exception.

**Why avoid exchanging implementations?** method_exchangeImplementations swaps the implementations behind two Method entries. The change affects other callers using those entries, potentially including a superclass if lookup found an inherited method. Swapping twice can undo the change. Multiple libraries can make ordering unpredictable. Prefer explicit wrappers, delegates or supported instrumentation. In an isolated legacy diagnostic, define the exact scope, prove signature compatibility and verify teardown before considering a swap.

**Can a category add storage?** An Objective-C category can group or add methods to an existing class. It cannot add ordinary instance variables. Avoid selector collisions. An Objective-C class extension can privately redeclare properties and add private declarations for a class you compile. A Swift extension can add conformance and computed behavior but cannot add stored instance properties.

**What about associated objects?** The runtime can associate a value with an object and a unique stable key using an ownership policy. This resembles a coat-check tag. It is useful for limited adapter state when subclassing is unavailable. A retained associated closure that captures the owner creates a cycle. A typed wrapper often makes ownership easier to review.

## Explain the lifetime

**Who releases an Objective-C object?** Under manual reference counting, ownership acquired through creation, copying or retaining must be balanced with release or autorelease. Under ARC, the compiler manages ordinary Objective-C object ownership. In mixed projects the compilation mode can differ by file. A strong cycle still needs an explicit break.

| Declaration | Meaning | Failure mode |
|---|---|---|
| assign | Direct assignment, appropriate for scalars | An object reference can dangle |
| retain or strong | Hold an ownership interest | Both sides of a relationship keep each other alive |
| copy | Store a copy according to the object's copying contract | A shallow copy can share nested objects |
| weak | Non-owning reference cleared on deallocation for supported objects | No owner remains to keep a delegate alive |

**Why copy a string?** A caller can pass a mutable subclass. A copied immutable value preserves the submitted text. An autorelease pool drains deferred releases at the end of a scope. It cannot reclaim objects kept strongly elsewhere. See the [batch import example](memory.md#separate-a-leak-from-a-peak).

**Does atomic make the model safe?** An Objective-C property declares an accessor contract. Synthesis can provide accessors and backing storage, often automatically. The atomic default protects individual synthesized accesses. A read followed by a separate increment and write can still lose an update. Nonatomic drops that accessor guarantee. Protect the complete invariant.

## Cross the language boundary

**Which header goes where?** An app target's bridging header imports Objective-C declarations for Swift. Modular frameworks typically expose public Objective-C declarations through their module. In Objective-C implementation files, import the generated ProductModuleName-Swift.h for eligible Swift declarations. Avoid a circular public header dependency.

**Why is my Swift method missing?** Verify target membership, module name, visibility and representable parameter types. An NSObject subclass with selected @objc members offers a narrow bridge. The attribute exposes an Objective-C entry point. Dynamic dispatch requirements are separate. A Swift-only generic function may need a concrete adapter. Inspect the generated interface and nullability rather than guessing the imported spelling.

Read [the runtime APIs](https://developer.apple.com/documentation/objectivec/objective-c-runtime), [KVO in Swift](https://developer.apple.com/documentation/swift/using-key-value-observing-in-swift), [importing Objective-C](https://developer.apple.com/documentation/swift/importing-objective-c-into-swift) and [importing Swift](https://developer.apple.com/documentation/swift/importing-swift-into-objective-c).

---

**Check yourself** — A property reads correctly but its observer stays silent. Give two explanations.

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Concurrency](concurrency.md) · [Next · Coding practice](coding.md)
