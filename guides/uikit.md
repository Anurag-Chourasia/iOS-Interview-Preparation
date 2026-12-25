# UIKit through a disappearing price

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#uikit)

A checkout row looks fine in English. Increase the text size and the price vanishes. Scroll and an old picture appears. Tap the visible corner of the button and nothing happens. Investigate each failure independently. Run the Swift examples separately on the main actor with UIKit.

## Pick the right lifecycle callback

**Why did the receipt keep showing yesterday's address?** Loading a view and showing it are separate events. A controller usually keeps its loaded view while another controller covers it. Popping back does not necessarily rebuild the view.

| Moment | Good use | Trap |
|---|---|---|
| loadView | Supply a custom root view for a programmatic screen | Accessing self.view before assigning the root can cause recursive loading |
| viewDidLoad | Install subviews, constraints and one-time bindings for this loaded view | Assuming it runs on every return |
| viewWillAppear | Refresh changed state before an appearance | Starting duplicate requests without checking freshness |
| viewWillLayoutSubviews | Prepare for a layout pass | Appending new constraints every pass |
| viewDidLayoutSubviews | Inspect resulting geometry or update a dependent path | Unconditionally invalidating layout again |
| viewDidAppear | Start work that requires an onscreen view | Treating each appearance as a unique customer visit |
| viewWillDisappear and viewDidDisappear | Coordinate departure and release work tied to visibility | Assuming disappearance proves permanent removal |

**Which one runs once?** Think of setting up a theatre and raising the curtain. The same stage can host several shows. A view can load before the audience arrives. A controller can also receive extra layout passes and interrupted transitions. Keep repeated work safe to run again.

```swift
import UIKit

final class Receipt: UIViewController {
    private(set) var loads = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        loads += 1
    }
}
let receipt = Receipt()
assert(!receipt.isViewLoaded)
receipt.loadViewIfNeeded()
receipt.loadViewIfNeeded()
assert(receipt.loads == 1)
```

**How do I choose a XIB, a storyboard or code?** A XIB can package a reusable piece of UI. A storyboard can show multiple scene relationships and segues. Code makes dynamic hierarchies and injected dependencies explicit. If a view supports archive loading, initialize it through init(coder:) as well as init(frame:), and wait for connected outlets before using them.

## Give the price room

**Why did the title push the price offscreen?** Auto Layout solves relationships between attributes. A constraint may require equality or set a limit. Priority determines what can yield. Two labels in a fixed space need a policy for surplus and shortage.

- Intrinsic content size is the size a view naturally requests based on its content. Some views have no intrinsic size along an axis.
- Hugging resists growing beyond that size. Lower hugging makes the title take spare width.
- Compression resistance resists becoming smaller. Give the price stronger horizontal resistance if the title can truncate first.

```swift
import UIKit

final class PriceRow: UIView {
    let title = UILabel()
    let price = UILabel()
    override init(frame: CGRect) {
        super.init(frame: frame)
        let row = UIStackView(arrangedSubviews: [title, price])
        row.axis = .horizontal
        row.spacing = 8
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        title.setContentHuggingPriority(.defaultLow, for: .horizontal)
        price.setContentHuggingPriority(UILayoutPriority(252), for: .horizontal)
        price.setContentCompressionResistancePriority(UILayoutPriority(760), for: .horizontal)
    }
    required init?(coder: NSCoder) { return nil }
}
let row = PriceRow(frame: CGRect(x: 0, y: 0, width: 185, height: 60))
row.title.text = "Lunch for the entire engineering team"
row.price.text = "₹840"
row.layoutIfNeeded()
assert(row.price.bounds.width >= row.price.intrinsicContentSize.width - 1)
assert(row.title.bounds.width < row.title.intrinsicContentSize.width)
```

**What does this example leave out?** It is programmatic only and receives a height from its parent. A self-sizing row needs vertical constraints that determine its height. A stack view arranges children along an axis using spacing, distribution and alignment. Its parent still needs to position it.

**What if both labels matter?** A priority cannot create pixels. Support Dynamic Type, allow wrapping or change the stack axis at accessibility sizes. Test narrow split views, long translations and right-to-left layouts. Pin reading controls to the safe area layout guide where appropriate. Let decorative backgrounds extend farther. Respond to actual container size, trait and safe-area changes, since rotation is only one way available space changes.

## Trace the touch

**Why does part of a visible button ignore taps?** The frame describes placement in the parent coordinate space. Bounds describe the view's own coordinates. A child can draw outside a parent when clipping is disabled. Standard hit testing can still reject that branch when the point lies outside the parent.

```swift
import UIKit

let root = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
let panel = UIView(frame: CGRect(x: 20, y: 20, width: 80, height: 80))
let buy = UIButton(frame: CGRect(x: 60, y: 10, width: 60, height: 44))
root.addSubview(panel)
panel.addSubview(buy)
let point = CGPoint(x: 110, y: 50)
assert(buy.bounds.contains(buy.convert(point, from: root)))
assert(root.hitTest(point, with: nil) === root)
panel.frame.size.width = 130
assert(root.hitTest(point, with: nil) === buy)
```

**Walk the numbers.** The original panel ends at x = 100. The button reaches x = 140. The point at 110 is inside the button but outside the panel. Expanding the panel fixes the hierarchy. When a view has a nonidentity transform, use bounds, center and coordinate conversion instead of relying on its frame.

**Do all ancestors receive the same tap?** Hit testing searches eligible subviews front to back for the deepest target. Hidden, noninteractive or nearly transparent views can be skipped. The resulting target normally stays associated with that touch as the finger moves. The responder chain routes unhandled events and actions through eligible responders such as views and controllers. Gesture recognizers can also participate and delay or cancel touch delivery.

**Why not add a tap recognizer everywhere?** Use a control's target-action mechanism for semantic control events such as primary activation. Add a pan or long-press recognizer for continuous or custom interactions. Observe began, changed, ended and cancellation as applicable. Negotiate conflicts with scrolling through recognizer delegate policies. Provide an accessible alternative to a gesture-only action.

## Reuse the view without reusing the answer

**Why did a stale picture survive cancellation?** A completion can already be scheduled. A cell is like a reusable table number in a restaurant. Seeing the same number again does not identify the same guest. Give each configuration a fresh token and validate it before applying a result.

```swift
import UIKit

final class MealCell: UITableViewCell {
    private var generation = 0

    func configure(name: String) -> Int {
        generation += 1
        var content = defaultContentConfiguration()
        content.text = name
        content.secondaryText = "Loading"
        contentConfiguration = content
        return generation
    }

    func apply(detail: String, generation expected: Int) {
        guard expected == generation,
              var content = contentConfiguration as? UIListContentConfiguration else { return }
        content.secondaryText = detail
        contentConfiguration = content
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        generation += 1
    }
}
let cell = MealCell(style: .default, reuseIdentifier: "meal")
let first = cell.configure(name: "Tea")
cell.prepareForReuse()
let second = cell.configure(name: "Tea")
cell.apply(detail: "Ready", generation: second)
cell.apply(detail: "Stale", generation: first)
let visible = cell.contentConfiguration as? UIListContentConfiguration
assert(visible?.secondaryText == "Ready")
```

**Why increment in configure too?** A visible cell can be reconfigured without being dequeued again. Reset content on every configuration. Cancel outdated work there and on reuse, and avoid strongly capturing the cell in a long-lived image request. Register the class and dequeue it using the same reuse identifier. Put custom subviews in contentView and install their constraints once.

**Which list would you choose?** A table handles a conventional vertical list. A collection view can also show a list and can mix grids, sections and horizontal groups. Start with compositional layout for those combinations. For genuinely custom geometry, subclass UICollectionViewLayout, compute layout attributes in prepare, report content size and serve attributes for visible rectangles and individual items. Invalidate cached attributes when available width or data changes.

**How do I keep scrolling smooth?** Measure slow frames. Move decoding away from cell configuration, use stable item IDs, prefetch selectively and apply targeted changes. An index path can point to a different meal after a refresh. See [memory and image budgets](memory.md#budget-the-pixels).

## Coordinate refresh and navigation

**Who decides what a tap does?** A reusable view can notify a class-bound, weak delegate about a selected meal. The owner decides whether to navigate, update a quantity or ignore it. Keep a strong owner elsewhere for that delegate.

```swift
import UIKit

@MainActor
protocol SelectionDelegate: AnyObject {
    func chose(_ meal: Int)
}

final class MealButton: UIButton {
    weak var selectionDelegate: (any SelectionDelegate)?
    func connect() {
        addTarget(self, action: #selector(choose), for: .primaryActionTriggered)
    }
    @objc func choose() { selectionDelegate?.chose(42) }
}

final class Recorder: SelectionDelegate {
    var chosen: Int?
    func chose(_ meal: Int) { chosen = meal }
}
let button = MealButton(frame: .zero)
let recorder = Recorder()
button.selectionDelegate = recorder
button.connect()
let actions = button.actions(forTarget: button, forControlEvent: .primaryActionTriggered)
assert(actions?.contains(NSStringFromSelector(#selector(MealButton.choose))) == true)
button.choose()
assert(recorder.chosen == 42)
```

This checks the registered selector and calls the handler directly. Test actual activation with a UI test in a running app, including VoiceOver activation.

**Where does pull-to-refresh end?** Attach a UIRefreshControl to the scroll view's refreshControl property and register for valueChanged. Start one owned refresh, await it, apply the snapshot on the main actor and call endRefreshing on success, error or cancellation. Put defer inside the async operation. A defer in the synchronous action ends the spinner as soon as it launches the task. If a newer refresh supersedes an older one, check ownership before hiding the newer spinner.

## Animate the right state

**What is Core Animation doing for a UIView?** A backing CALayer represents visual properties such as opacity, corner radius and contents. UIView handles layout, events and accessibility. UIKit animations are convenient for changes to view properties or constraints. For a constraint transition, lay out the start, change the constant, then animate layoutIfNeeded on the shared ancestor.

**Why does the layer snap back?** An explicit animation can change what is presented onscreen while the model layer still holds its old destination. Write the final value to the model. The presentation layer can provide a starting point if you interrupt an animation.

```swift
import UIKit

let badge = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
let layer = badge.layer
layer.cornerRadius = 20
let fade = CABasicAnimation(keyPath: "opacity")
fade.fromValue = layer.presentation()?.opacity ?? layer.opacity
fade.toValue = Float(0.25)
fade.duration = 0.2
CATransaction.begin()
CATransaction.setDisableActions(true)
layer.opacity = 0.25
CATransaction.commit()
layer.add(fade, forKey: "highlight")
layer.removeAnimation(forKey: "highlight")
assert(layer.opacity == 0.25)
```

This checks the stored destination. To judge appearance, run an onscreen transition with interruptions and Reduce Motion enabled.

**How do you build a custom presentation?** Use a transitioning delegate to provide an animator conforming to UIViewControllerAnimatedTransitioning. Obtain views, frames and the container from the transition context. Install the incoming view, animate and call completeTransition exactly once with the actual outcome. For an interactive dismissal, drive progress using the gesture, finish or cancel it, and restore the correct hierarchy on cancellation. Test a swipe that reverses halfway.

## References

Consult Apple's [controller lifecycle](https://developer.apple.com/documentation/uikit/uiviewcontroller), [hit testing](https://developer.apple.com/documentation/uikit/uiview/hittest(_:with:)), [cell reuse](https://developer.apple.com/documentation/uikit/uitableviewcell/prepareforreuse()) and [transition context](https://developer.apple.com/documentation/uikit/uiviewcontrollercontexttransitioning).

---

**Check yourself** — An old image returns after the cell displays the same order again. Why is comparing order IDs insufficient?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Human Interface Guidelines](interface.md) · [Next · SwiftUI](swiftui.md)
