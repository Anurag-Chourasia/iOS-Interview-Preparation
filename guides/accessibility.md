# Can a customer confirm the right total?

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#accessibility)

A sighted tester sees “£12.50” beside a bright green checkmark. VoiceOver announces “image, button”. A customer using large text sees the digits without the currency. **What information and actions must survive a different way of using the app?**

Use a fictional checkout. The separate Swift blocks target iOS 17 or later. They verify configured properties or construct views. Listen to the actual device before claiming a spoken result.

## Name the action and its state

**What does VoiceOver need?** VoiceOver is a screen reader. People move accessibility focus through elements, hear descriptions and activate actions. A control needs an understandable name, a current state when relevant, the correct role and a usable action. Start with a native control.

| Property | Checkout example | Failure |
|---|---|---|
| Label | “Show total details” | “Button” repeats a role without naming the action |
| Value | Localized amount including currency | Reading only digits loses the currency |
| Traits | Button, selected or disabled as appropriate | A tappable drawing announced as static text |
| Hint | A nonobvious consequence, if needed | Required information hidden in optional hints |
| Identifier | A stable automation key | Speaking the developer's lookup key to the customer |

```swift
import UIKit

@MainActor func detailsButton(pence: Int, locale: Locale) -> UIButton {
    let button = UIButton(type: .system)
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.locale = locale
    formatter.currencyCode = "GBP"
    let amount = NSDecimalNumber(decimal: Decimal(pence) / 100)
    button.setTitle("Show total details", for: .normal)
    button.accessibilityLabel = "Show total details"
    button.accessibilityValue = formatter.string(from: amount)
    button.accessibilityIdentifier = "checkout.total.details"
    return button
}
let details = detailsButton(pence: 1250, locale: Locale(identifier: "en_GB"))
assert(details.accessibilityLabel == "Show total details")
assert(details.accessibilityValue?.contains("12.50") == true)
assert(details.accessibilityIdentifier != details.accessibilityLabel)
```

**Does passing this assertion guarantee correct speech?** No. It checks only the formatted value and control metadata. Verify the button role in a running app. Listen for pounds and pence with the relevant locale, voice and settings. Test zero, one penny, a refund and a larger amount. Localize the example's English label in a product. If replacing attributed speech with a plain string, compare the spoken result before and after. Keep speech attributes when they carry required pronunciation or language information.

**Which images should be focusable?** Hide purely decorative artwork. Describe meaningful images by their purpose or information. If an icon is part of a named button, a separate image announcement can create a redundant stop. A status communicated only by a green tick needs a textual equivalent.

## Choose the stops and their order

**What is an accessibility element?** Setting isAccessibilityElement to true makes the object a focusable semantic unit. A container exposing children typically stays non-element itself. Group fields that form one thought. Avoid merging separate actions into an announcement that cannot be operated.

```swift
import UIKit

let row = UIView()
let summary = UILabel()
let edit = UIButton(type: .system)
summary.text = "Tea, quantity two"
edit.setTitle("Edit tea", for: .normal)
row.addSubview(edit)
row.addSubview(summary)
row.isAccessibilityElement = false
row.accessibilityElements = [summary, edit]
let first = row.accessibilityElements?.first as? UILabel
assert(first === summary)
```

**Why override the order?** Only when natural traversal fails the task. Make the user hear which item they are editing before presenting Edit. Retest after layout direction changes, insertion and removal. Keep the list synchronized with visible content.

**How do reusable cells break this?** The previous item's label, value, traits or custom actions can remain attached when the cell is reused. Reconfigure all of them from the current model. If a row exposes separate Edit and Remove controls, ensure the parent does not hide them. Do not make swipe the only way to remove an item.

**How would you expose a custom stepper?** Prefer a native stepper. If custom, expose the adjustable trait, implement increment and decrement, update the value and communicate limits. Add named UIAccessibilityCustomAction objects for secondary operations with handlers that report success accurately. Test that each action targets the current item's stable ID.

## Let content grow

**What is Dynamic Type?** A user can request larger or smaller text. Use preferred text styles and layouts that adapt to the resulting content. A fixed-height row with a scalable font is still a fixed-height row.

```swift
import UIKit

let label = UILabel()
label.numberOfLines = 0
label.adjustsFontForContentSizeCategory = true
let base = UIFont.systemFont(ofSize: 17, weight: .medium)
let metrics = UIFontMetrics(forTextStyle: .body)
label.font = metrics.scaledFont(for: base)
let normal = UITraitCollection(preferredContentSizeCategory: .large)
let large = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraLarge)
let a = metrics.scaledFont(for: base, compatibleWith: normal)
let b = metrics.scaledFont(for: base, compatibleWith: large)
assert(b.pointSize > a.pointSize)
assert(large.preferredContentSizeCategory.isAccessibilityCategory)
```

**What about a custom font?** Start from the unscaled design font, apply UIFontMetrics for the corresponding text style and opt into updates. Scaling an already scaled font again compounds the adjustment. Read preferredContentSizeCategory from the relevant traits when choosing an alternate layout. Let labels wrap, stack amount and description vertically, and provide scrolling when necessary.

**How would you support SwiftUI?** Use semantic fonts, controls with meaningful labels and explicit grouping for related static content. Switch layout when text grows. Keep actionable children operable.

```swift
import SwiftUI

struct TotalRow: View {
    @Environment(\.dynamicTypeSize) private var size
    let formatted: String
    var body: some View {
        let layout = size.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
        layout {
            Text("Order total").font(.body)
            Text(formatted).font(.headline)
        }
        .accessibilityElement(children: .combine)
    }
}
let total = TotalRow(formatted: "£12.50")
assert(total.formatted == "£12.50")
```

Combining two pieces of static text is appropriate here. A nearby dispute button should retain its own focus stop. Check intermediate sizes too. Long translations can run out of space well before an accessibility category.

## Preserve meaning during change

**When should the phone speak without a swipe?** A payment failure may warrant a short announcement. A new screen may need screenChanged with a sensible initial target. A local update that changes available controls may need layoutChanged. Do not repeatedly steal focus for each progress tick. If a confirmation is important, leave it available on screen after speech ends.

**What if a selected item disappears?** Move focus to the next logical row or the empty-state heading after the UI settles. Preserve focus when only a price changes. Repeatedly recreating an entire list can interrupt a user halfway through an action.

**How do motion and transparency preferences affect design?** When Reduce Motion is enabled, replace unnecessary travel or parallax with a calmer transition while preserving feedback. For Reduce Transparency, use a sufficiently opaque surface behind text. Reevaluate when settings change. Check both appearances and increased contrast.

**How much contrast is enough?** [WCAG 2.2](https://www.w3.org/TR/WCAG22/) provides web criteria useful as a design reference. At level AA, ordinary text generally needs 4.5 to 1 and qualifying large text 3 to 1, subject to the criterion's exceptions. Check the rendered foreground and background. Avoid using color alone to distinguish failed and successful states. A contrast check by itself cannot establish native app accessibility.

## Test a complete purchase

**Can Accessibility Inspector certify the flow?** It can inspect hierarchy, names, values, traits and many common issues. It cannot tell whether the focus order makes sense to a customer or whether an announcement arrived at the wrong moment. Run audits on representative screens and follow them with task-based checks.

| Input or output | Try this | Failure to record |
|---|---|---|
| VoiceOver | Find the total, change quantity and return to the same item | Currency omitted, focus lost or duplicate controls |
| Switch Control | Scan to Edit and Confirm without a drag | Unreachable control or exhausting scan order |
| AssistiveTouch | Complete the action with a simple alternative gesture | A required multi-finger interaction with no alternative |
| Speak Screen | Listen to the instructions in reading order | Missing or incoherent text despite a visually correct page |
| Largest text size | Navigate a small phone in portrait and landscape | Price, error or primary action clipped |

Switch Control supports selecting items through switches and scanning. AssistiveTouch provides alternative ways to operate touch and hardware actions. Speak Screen reads onscreen content. It is a different check from moving VoiceOver focus and activating individual controls.

**What does a useful bug report contain?** Include device, OS, language, text size, assistive technology settings, exact navigation steps, expected information and the actual spoken or visual result. Use synthetic orders. Retest the complete flow after a fix, including cancellation and a failed payment.

Read [Apple's accessibility guidance](https://developer.apple.com/design/human-interface-guidelines/accessibility), [UIFontMetrics](https://developer.apple.com/documentation/uikit/uifontmetrics) and the [accessibility framework overview](https://developer.apple.com/documentation/accessibility).

---

**Check yourself** — What can pass a label assertion yet still sound wrong when a customer hears the total?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · SwiftUI](swiftui.md) · [Next · Localization](localization.md)
