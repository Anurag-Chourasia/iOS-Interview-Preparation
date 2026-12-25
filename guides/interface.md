# A checkout you can use with one hand

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#human-interface-guidelines)

An interviewer shows a screen with five tabs, three floating buttons and an alert after every tap. **What should change first?** Ask the customer to find an existing order, edit the pickup time and return without losing the draft. Observe where the interface makes them guess.

## Choose a destination

Apple's [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) explain platform expectations for navigation, controls, feedback and accessibility. Familiar behavior lets customers transfer what they already know. Consistency means equivalent actions behave predictably. It does not require identical layouts on every device.

**Tabs or a navigation bar?** Tabs switch between peer destinations like Browse, Orders and Account. Preserve each destination's history when practical. A navigation bar identifies the current place in a hierarchy and provides back navigation and relevant actions. Use a toolbar for actions. Making Pay a tab turns a consequential action into a place someone can enter by accident.

**How does the design adapt?** A narrow screen can push from orders to detail. A wider container can show the list beside the selected order. Retain selection by ID when the screen narrows. Test split view, safe areas, keyboards, Dynamic Type and right-to-left layout. Device name alone cannot tell you the available space.

```swift
enum Destination: Equatable { case list, detail(Int), split(Int?) }
func presentation(hasRoom: Bool, selection: Int?) -> Destination {
    if hasRoom { return .split(selection) }
    if let selection { return .detail(selection) }
    return .list
}
assert(presentation(hasRoom: true, selection: 42) == .split(42))
assert(presentation(hasRoom: false, selection: 42) == .detail(42))
```

The layout decides whether there is room. The selection survives because it belongs to the feature rather than one arrangement of columns.

## Decide whether to interrupt

**Should editing the pickup time push a new screen?** A sheet suits a bounded edit with clear completion and cancellation. A full-screen presentation suits a focused task such as capturing a document. A popover can anchor a compact choice to a source control on a roomy display. Design for compact adaptation and dismissal with unsaved changes.

**Action sheet or alert?** An action sheet offers choices related to an intentional action. An alert interrupts to communicate an important problem or obtain a necessary decision. Explain the consequence in plain language. Use an inline message for a recoverable field error. On iPad, give a popover-style action sheet a valid anchor.

**How many buttons?** Use the smallest useful set. Acknowledgement may need one. A destructive confirmation usually needs the specific action and a safe way out. If an alert is becoming a menu, move the alternatives to an action sheet or dedicated screen. Avoid a memorized button count detached from context. See [alerts](https://developer.apple.com/design/human-interface-guidelines/alerts).

## Pick the control by the decision

| Decision | Starting control | Pressure test |
|---|---|---|
| Submit the order | Button with a clear verb | Disable or reconcile repeated submission while pending |
| Keep a preference on or off | Switch | Does the setting actually change immediately? |
| Pick one of a few short peer options | Segmented control | Can translated titles still fit? |
| Choose a pickup slot from many values | Picker or searchable list | Can the customer spot unavailable times? |
| Adjust quantity by small increments | Stepper beside a visible value | Would changing from 1 to 80 require 79 taps? |
| Enter instructions | Text field or editor | Can the customer dismiss the keyboard and correct errors? |

**Is a 20-point icon too small?** The artwork and the interactive region are separate. Aim for a comfortable iOS hit area around 44 × 44 points for ordinary controls, allow spacing and test near edges. A layout can draw a larger icon while a parent still clips hit testing. See [buttons](https://developer.apple.com/design/human-interface-guidelines/buttons) and the [missed tap example](uikit.md#trace-the-touch).

**What belongs on the primary button?** Use a specific action such as “Confirm pickup”. Show the relevant price and any irreversible effect nearby. Use visual emphasis sparingly. Preserve a meaningful accessible label in loading, success and error states.

## Provide feedback without hiding actions

**What should the phone feel like?** Use selection feedback for a changed choice, impact feedback for a physical metaphor and notification feedback for success, warning or error. In UIKit select the corresponding feedback generator, prepare shortly before a predictable event and trigger it at the actual state change. Never signal payment success when the request merely started. Provide a visible or spoken equivalent. See [playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics).

**Is Haptic Touch just renamed 3D Touch?** Older 3D Touch interactions relied on pressure sensing on supported hardware. Haptic Touch commonly uses a sustained touch. A context menu offers relevant actions such as reorder or share without requiring pressure. Keep essential actions reachable through visible controls and assistive technologies too.

## Read it at dusk

**Why did the border disappear in Dark Mode?** Use semantic colors and appearance-aware assets. A layer assigned a resolved CGColor can keep an old value after the environment changes. Update resolved colors when relevant traits change. Check contrast, increased contrast and transparency settings. Pair status colors with words or shapes.

**What is the system font?** San Francisco is the familiar Latin system family on iOS. Use platform text styles and let the system choose appropriate faces for the script. Prefer a meaningful hierarchy over many fixed sizes. Support line wrapping and [Dynamic Type](accessibility.md#let-content-grow).

**How do SF Symbols help?** System symbols provide familiar concepts with weights and scales that can align with text. Use Image(systemName:) or UIImage(systemName:), check OS availability and supply a fallback when necessary. Label an icon-only action by its purpose. A trash symbol cannot tell someone which order will be removed.

Read [typography](https://developer.apple.com/design/human-interface-guidelines/typography) and [SF Symbols](https://developer.apple.com/sf-symbols/). Then try the entire flow with large text, no haptics and only one hand.

---

**Check yourself** — A customer must choose one pickup slot from 40 options. Which control works at the largest text size?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Dynamic programming and windows](state.md) · [Next · UIKit](uikit.md)
