# SwiftUI through a cart that forgets its edits

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#swiftui)

A customer changes a quantity, opens delivery options and returns. The quantity resets. Sometimes typing in one row changes another. Start by asking **who owns the value, what identifies the row and what event should end the edit?**

Examples target iOS 17 or later. Use Swift 6 and try each independently. The assertions exercise local logic or construct views. Use a running app for the interaction drills.

## A description with an identity

**Why can a new view value keep old state?** A SwiftUI view describes what the interface should look like for a given input. UIKit often puts you in charge of changing properties on an existing object. SwiftUI can ask for a fresh description and reconcile it with an existing interface. Think of reprinting a restaurant's order ticket. The paper is new. The order number tells the kitchen which meal it belongs to.

**What is a View?** A protocol lets many types participate in composition. A custom view commonly supplies a body whose concrete type depends on the structure of the content. Returning `some View` hides that concrete type from callers while preserving it for the compiler. A result builder can turn conditional branches into one composite type.

```swift
import SwiftUI

struct Summary<Content: View>: View {
    let title: String
    let content: Content
    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading) {
            Label(title, systemImage: "basket")
            content
        }
    }
}
let paid = false
let summary = Summary("Cart") {
    Text("Two items")
    if !paid { Text("Payment pending") }
}
assert(summary.title == "Cart")
```

**Why a builder instead of AnyView?** A builder combines expressions, optional content and branches into typed content. AnyView erases those details at a boundary that really needs one common type. Wrapping every row can hide structure from the framework and complicate performance analysis. Prefer ordinary composition when you know all branches.

**Which part owns identity?** Structural position and type matter, as do explicit IDs in collections. A fresh UUID on every access tells SwiftUI it is looking at a new row each time. Using an index as identity when rows move can attach editing state to the wrong item. Use a stable line-item ID. Two portions of the same meal with different instructions might share a product ID.

**What resets state deliberately?** Changing an explicit id can end the old subtree's lifetime. That can be appropriate when switching accounts. Using it to force a refresh can also discard focus, scroll position and drafts. A body evaluation alone does not prove the underlying UI was recreated.

## Find the source of truth

**Who owns an edit?** A parent can own a draft in State. A child receives a Binding to read and write that same storage. A plain value is enough for display. Property wrappers express how a property connects to storage or an external dependency. A binding is like a spare key to one locker. Copying the locker contents creates a different draft.

```swift
import SwiftUI

struct Quantity: View {
    @Binding var count: Int
    var body: some View {
        Stepper("Quantity: \(count)", value: $count, in: 1...12)
    }
}
struct CartForm: View {
    @State private var count = 1
    @State private var note = ""
    var body: some View {
        Form {
            Quantity(count: $count)
            TextField("Delivery instructions", text: $note)
            Button("Confirm") { print("Order submitted") }
                .disabled(note.count > 120)
        }
    }
}
let form = CartForm()
```

**What if Cancel must discard edits?** Use a draft with a clear starting point. Validate again at submission, copy it into the shared model only on confirmation and decide what happens if remote data changes during editing. A binding directly into the committed order makes cancellation much harder. A constant binding is convenient for a static preview but cannot persist user changes.

**When do StateObject and ObservedObject differ?** With an ObservableObject, StateObject establishes an object lifetime tied to a view identity. Use ObservedObject to observe an instance supplied by another owner. Reconstructing an observed model in body risks throwing away work. Changing an initializer argument does not by itself recreate a StateObject at a stable identity.

**Does Combine redraw everything?** Combine connects publishers and subscribers. A Published property on an ObservableObject participates in object change notifications. Subscribers to its projected publisher receive the incoming value during willSet. If they immediately read the property, they may see the previous value. Use the emitted value.

```swift
import Combine

final class LegacyCart: ObservableObject {
    @Published var quantity = 1
}
let cart = LegacyCart()
var observed: [Int] = []
let token = cart.$quantity.sink { observed.append($0) }
cart.quantity = 3
assert(observed == [1, 3])
token.cancel()
```

**What changes with Observation?** With the Observable macro, SwiftUI can track observable properties read while evaluating body. Keep an owned observable instance in State. Use Bindable when an editor needs bindings to its properties. Mutating an unrelated field need not invalidate a view that never reads it. This does not turn the model into a thread-safe object.

```swift
import SwiftUI
import Observation

@MainActor @Observable final class Draft {
    var note = ""
    var quantity = 1
}
struct Notes: View {
    @Bindable var draft: Draft
    @Environment(\.isEnabled) private var enabled
    var body: some View {
        TextField("Note", text: $draft.note)
            .opacity(enabled ? 1 : 0.5)
    }
}
let draft = Draft()
let editor = Notes(draft: draft)
draft.note = "No cutlery"
assert(editor.draft.note == "No cutlery")
```

**What goes in the environment?** Read contextual values such as locale, enabled state or dismiss with Environment. Use EnvironmentObject for an ancestor-provided ObservableObject. For an observable model, inject it with environment and read it by type with Environment. A missing required model can fail at runtime. Supply dependencies in previews and tests too. Pass a narrow input explicitly when only one child needs it.

## Make the layout explain itself

**How does a view decide its size?** A parent proposes space, a child reports a size, and the parent places it. A proposal can leave an axis unspecified. UIKit Auto Layout instead solves constraints between attributes. A frame modifier adds a layout layer around its content. A child can still draw beyond it.

**Which stack?** HStack puts siblings alongside each other, VStack stacks them vertically and ZStack layers them in depth. Use alignment guides when baselines matter. A horizontal summary that cannot fit at larger text sizes can offer a vertical alternative with ViewThatFits. Make the horizontal candidate report its required width, or it might accept a truncated proposal.

```swift
import SwiftUI

struct ReceiptChip: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(8).background(.yellow, in: Capsule())
    }
}
struct Price: View {
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                Text("Delivery total")
                Text("₹840").modifier(ReceiptChip())
            }.fixedSize(horizontal: true, vertical: false)
            VStack(alignment: .leading) {
                Text("Delivery total")
                Text("₹840").modifier(ReceiptChip())
            }
        }
    }
}
let price = Price()
```

**Why does moving padding change the yellow area?** Each modifier wraps what came before it. Here the background surrounds padded content. Applying the background first leaves the outer padding unpainted. Add different colored borders between modifiers to find which layer expanded. Extract a ViewModifier for shared styling and a reusable view for behavior with its own inputs.

**When does GeometryReader cause trouble?** It offers geometry and coordinate conversion but can consume the available space as a container. Measure in a background or overlay when a sibling should determine size. A PreferenceKey lets descendants communicate values upward. Define a default and a reduction rule for multiple children. Avoid writing a measured width into state that resizes the same view indefinitely.

```swift
import SwiftUI

struct Widest: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
var width = Widest.defaultValue
for measurement: CGFloat in [72, 115, 90] {
    Widest.reduce(value: &width) { measurement }
}
assert(width == 115)
```

**When should I implement Layout?** Use a custom container when the placement rule itself is unusual, such as wrapping tags into lines. In sizeThatFits, measure children under the proposal and return the combined size. In placeSubviews, use the same row breaks, honor the bounds origin and place each subview. Recompute cached measurements after a width or font change. An unspecified width needs a defined policy.

**How do I keep checkout above the home indicator?** Put persistent controls in a safeAreaInset so scrollable content has room to reach the end. Let a decorative background ignore safe areas separately. Test the keyboard, split view and a landscape phone.

## Navigate with data

**Why did tapping a notification push two screens?** Two handlers appended the same route. Use one owner for navigation and decide whether a deep link replaces or extends the stack. A typed route array is convenient for a known set of destinations. NavigationPath can hold heterogeneous hashable values when the stack spans independent modules.

```swift
import SwiftUI

enum Route: Hashable { case order(Int), receipt(Int) }
func receiptPath(id: Int, allowed: Set<Int>) -> [Route] {
    guard allowed.contains(id) else { return [] }
    return [.order(id), .receipt(id)]
}
struct Orders: View {
    @State private var path: [Route] = []
    var body: some View {
        NavigationStack(path: $path) {
            Button("Open sample") { path = receiptPath(id: 42, allowed: [42]) }
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .order(let id): Text("Order \(id)")
                    case .receipt(let id): Text("Receipt \(id)")
                    }
                }
        }
    }
}
assert(receiptPath(id: 42, allowed: [42]) == [.order(42), .receipt(42)])
assert(receiptPath(id: 51, allowed: [42]).isEmpty)
```

**Where does this demo stop?** A real deep link must validate scheme, host and payload, resolve the active account and confirm access with the service. A local set only models the decision. Restore routes from stable identifiers and handle deleted records. Avoid pushing from multiple appearance callbacks.

**Why migrate from NavigationView?** NavigationStack gives direct control over a stack of values. NavigationSplitView expresses a multi-column hierarchy. NavigationView is the older approach. Plan availability and restoration behavior before changing existing flows.

**Which presentation is appropriate?** A sheet works for a bounded edit, a fullScreenCover for an immersive task and a popover for contextual choices on a spacious display. A popover may adapt in compact spaces. Prefer one optional item representing the active presentation over several independent booleans that can disagree.

## Animate change without losing meaning

**Why did unrelated labels slide around?** A broad animation transaction can include additional changes. Use animation with a specific value near the affected view for a local, implicit animation. Use withAnimation around an explicit state change when several views should move together. A transition describes insertion and removal. It still needs an animated transaction to interpolate.

```swift
import SwiftUI

struct ReceiptFold: View {
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var expanded = false
    var body: some View {
        VStack {
            Button {
                withAnimation(reduce ? nil : .easeInOut) { expanded.toggle() }
            } label: {
                Label(expanded ? "Hide fees" : "Show fees", systemImage: "receipt")
            }
            if expanded { Text("Delivery ₹40").transition(.opacity) }
        }
    }
}
let fold = ReceiptFold()
```

**Why Button over onTapGesture?** Button expresses an action to the system and supports standard activation and accessibility behavior. Use gestures when the gesture itself matters. Text communicates words, Image supplies a visual and Label combines a title with an icon. Hide purely decorative images from accessibility. Provide a meaningful name and current value for custom controls. Test VoiceOver order and large text rather than judging a screenshot alone.

**How would you draw a progress mark?** A Shape describes a path inside its proposed rectangle. Expose animatable data if a custom numeric parameter should interpolate. Use Canvas when drawing many elements together is more appropriate. Supply separate accessibility semantics for meaningful graphics.

```swift
import SwiftUI

struct DividerMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
let line = DividerMark().path(in: CGRect(x: 5, y: 2, width: 40, height: 12))
assert(line.boundingRect.width == 40)
```

## Explain a flickering list

**List or ForEach?** List supplies a scrolling container with platform row behavior. ForEach produces identified content for a parent, including List or a stack. A LazyVStack in a ScrollView creates children on demand. That reduces initial work but gives no promise that every offscreen resource will be immediately released.

**What if every scroll starts a request?** onAppear can run again. A task modifier starts asynchronous work associated with the view's lifetime. A task with an ID restarts as the ID changes and SwiftUI requests cancellation of the previous work. A loader still needs to cooperate. Deduplicate in-flight requests, cache reusable results and commit only to the current selection.

```swift
import SwiftUI

struct Status: View {
    let orderID: Int
    let fetch: @Sendable (Int) async throws -> String
    @State private var message = "Loading"
    var body: some View {
        Text(message).task(id: orderID) {
            message = "Loading"
            do {
                let value = try await fetch(orderID)
                try Task.checkCancellation()
                message = value
            } catch {
                if !Task.isCancelled { message = "Unavailable" }
            }
        }
    }
}
let example = Status(orderID: 42) { _ in "Ready" }
assert(example.orderID == 42)
```

**What if the work must survive navigation?** Move its lifetime to a longer-lived owner. A task modifier does not grant background execution when the app is suspended. Choose a supported system mechanism for the actual work, such as a background URLSession transfer. Isolate UI updates on the main actor and move expensive synchronous processing off it.

**Why does body run so often?** Trace which observable fields, bindings and environment values are read. Profile on a representative device using Instruments. Compare update frequency and duration with actual frame delays. Narrow dependencies, avoid unstable IDs and move repeated sorting or image decoding out of body. A cheap reevaluation is often harmless.

**What can leak in a value-based view?** The view description may be short-lived while state storage, an observed class or a retained task persists. Trace any model → subscription → closure → model cycle. Tie teardown to the correct owner and verify deallocation after navigation.

## Cross the UIKit boundary

**Should a UIKit app be rewritten to use SwiftUI?** Choose one feature with clear inputs and outputs. Present a UIHostingController with the SwiftUI root or embed it using child controller containment. Keep one navigation owner. For the other direction, UIViewRepresentable creates and updates a UIKit view. A coordinator can translate delegate callbacks or target actions back to a binding.

```swift
import SwiftUI
import UIKit

struct LegacySwitch: UIViewRepresentable {
    @Binding var enabled: Bool
    @MainActor final class Coordinator: NSObject {
        var binding: Binding<Bool>
        init(_ binding: Binding<Bool>) { self.binding = binding }
        @objc func change(_ sender: UISwitch) { binding.wrappedValue = sender.isOn }
    }
    func makeCoordinator() -> Coordinator { Coordinator($enabled) }
    func makeUIView(context: Context) -> UISwitch {
        let control = UISwitch()
        control.addTarget(context.coordinator, action: #selector(Coordinator.change(_:)),
                          for: .valueChanged)
        return control
    }
    func updateUIView(_ view: UISwitch, context: Context) {
        context.coordinator.binding = $enabled
        if view.isOn != enabled { view.setOn(enabled, animated: false) }
    }
}
let preview = LegacySwitch(enabled: .constant(true))
assert(preview.enabled)
```

**Where can this bridge break?** A coordinator that captures the original value-type wrapper can write through a stale binding. Refresh its inputs, avoid emitting changes while applying identical state and clean up observers in dismantleUIView if you registered any. UIKit remains useful for an existing custom control or interaction whose required behavior is difficult to reproduce with the target SwiftUI APIs.

**Is MVVM required?** No. Keep simple presentation state local. Move rules into a model when they deserve independent tests or sharing. Avoid adding one object per small view just to match a diagram.

**How would you prove the cart fix?** Unit-test validation and route construction. Run a UI test that edits the second row, inserts a new first row, opens delivery options, returns and verifies the edited item by ID. Repeat with large text, a slow response and cancellation. Previews help compare variants but cannot establish navigation, memory or assistive technology behavior.

See Apple's [Observation migration guide](https://developer.apple.com/documentation/swiftui/migrating-from-the-observable-object-protocol-to-the-observable-macro), [Layout](https://developer.apple.com/documentation/swiftui/layout), [NavigationStack](https://developer.apple.com/documentation/swiftui/navigationstack), [UIViewRepresentable](https://developer.apple.com/documentation/swiftui/uiviewrepresentable) and [UIHostingController](https://developer.apple.com/documentation/swiftui/uihostingcontroller).

---

**Check yourself** — How can a fresh view value keep an old draft? Name a change that intentionally resets the draft.

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · UIKit](uikit.md) · [Next · Accessibility](accessibility.md)
