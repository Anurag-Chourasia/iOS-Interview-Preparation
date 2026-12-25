# iOS Interview Preparation

**[Start practicing →](https://anurag-chourasia.github.io/iOS-Interview-Preparation/)**

Try one question. Open the lesson to check your answer. Choose **Done** or **Review later**. Your browser saves your place automatically.

[819 iOS questions](https://anurag-chourasia.github.io/iOS-Interview-Preparation/questions.html) · [41 Swift exercises](https://anurag-chourasia.github.io/iOS-Interview-Preparation/questions.html#t27) · [Top 50](https://anurag-chourasia.github.io/iOS-Interview-Preparation/questions.html#top50) · [Practice rounds](https://anurag-chourasia.github.io/iOS-Interview-Preparation/workshop.html)

<details>
<summary>Study plans and progress</summary>

[Choose your level](ROADMAP.md) · [Chapter index](QUESTIONS.md) · [Timed mocks](https://anurag-chourasia.github.io/iOS-Interview-Preparation/workshop.html#mocks) · [Swift package](Practice/README.md)

The tracker starts with 30 days. Switch plans at any time. Each plan keeps its own progress.

[7-day revision](7-DAYS.md) · [30-day preparation](30-DAYS.md) · [90-day course](90-DAYS.md) · [Saving and backups](PROGRESS.md)

</details>

<details>
<summary>Browse all 32 chapters</summary>

## Try a five-minute interview

An order was ready. Then the screen went back to “Preparing”. What happened?

[Pick your round](guides/order-tracking-interview.md), explain your answer aloud and expand the comparison. Change the order in which the updates arrived. Does your answer still hold?

## Start with the fundamentals

- [Swift fundamentals](guides/swift.md) — investigate a saved basket that changed after checkout. Predict when a copy, a closure or a lazy property can surprise you.
- [41 coding exercises](guides/coding.md) — practice algorithms in Swift, from a duplicate scan to copying a cyclic graph. Each block runs independently.
- [Objective-C runtime](guides/runtime.md) — investigate a missing observation callback across a language boundary.
- [Memory management](guides/memory.md) — diagnose a menu that gets heavier after each visit.
- [Concurrency](guides/concurrency.md) — explain how two customers can claim the same seat and test the fix.

## Build an interface

- [Human Interface Guidelines](guides/interface.md) — choose controls, feedback and navigation for a one-handed checkout.
- [Accessibility](guides/accessibility.md) — verify currency, focus order, actions and large text through checkout.
- [Localization](guides/localization.md) — keep the currency and pickup time correct across language changes.
- [UIKit](guides/uikit.md) — investigate disappearing prices, missed taps and stale cell updates.
- [SwiftUI](guides/swiftui.md) — track a lost edit through identity, data flow, layout and navigation.

## Connect the feature

- [Persistence](guides/persistence.md) — save a draft offline and resolve conflicting edits.
- [Platform features](guides/features.md) — choose between widgets, intents, media capture and on-device processing.
- [Notifications](guides/notifications.md) — trace a delayed pickup alert from provider to destination.
- [Architecture and SOLID](guides/architecture.md) — test a broken substitution, sketch feature boundaries and choose which complexity to keep.
- [Networking](guides/networking.md) — validate responses, handle stale data, retry safely and design for unreliable connections.
- [RxSwift](guides/rxswift.md) — trace events, predict what reaches the screen and test a broken assumption.

## Verify and ship

- [Debugging](guides/debugging.md) — turn an intermittent failure into a useful crash report and regression test.
- [Code quality](guides/quality.md) — review a shorter implementation that changes behavior.
- [Testing](guides/testing.md) — catch a stale reply with six XCTest cases, including a SQLite reopen test.
- [Security](guides/security.md) — prevent a late token refresh from reviving a signed-out session.
- [Performance](guides/performance.md) — reconcile a healthy frame-rate average with a visible hitch.
- [CI and delivery](guides/delivery.md) — track the exact artifact that passed release checks.
- [App Store distribution](guides/distribution.md) — diagnose signing, beta and purchase failures.

## Design for production

- [System design](guides/design.md) — sketch a feed, chat, call, driver app, shopping cart or banking flow.
- [Fintech](guides/fintech.md) — reconcile an uncertain payment and preserve the smallest currency unit.
- [Large-scale systems](guides/scale.md) — decide whether to expand a rollout when clicks rise but customers struggle.

</details>

<details>
<summary>Run the examples and practice with a partner</summary>

## Run the examples

Most Swift blocks are independent. Save one as `main.swift` and run `swift -swift-version 6 main.swift` on a Mac with the relevant SDK. Use an iOS playground or app target for UIKit, SwiftUI and accessibility examples. For XCTest, combine the blocks from the testing chapter in a test target. The RxSwift examples were tested with RxSwift 6.10.2.

The examples use fictional inputs. They isolate individual decisions and omit production setup. Device behavior, signing, review requirements and service APIs can change. Check the linked primary documentation for your target environment.

## How the guide was checked

The examples were exercised with Swift 6 on macOS, XCTest, RxSwift and an iOS simulator as appropriate. A script that constructs a view does not verify its visual layout, spoken output or real-world interactions. Use the device drills in the chapters to check those behaviors. Store submissions, payments and provider integrations are design exercises.

## Practice in pairs

Try the [behavioral interview rehearsal](guides/behavioral.md) with a real example of disagreement, failure or mentoring.

One person explains a fix. The other changes a constraint halfway through. Swap roles and identify the smallest test that distinguishes the two designs.

</details>

## Contribute

[Report a confusing answer or bug](https://github.com/Anurag-Chourasia/iOS-Interview-Preparation/issues/new?template=correction.md), [suggest a missing topic](https://github.com/Anurag-Chourasia/iOS-Interview-Preparation/issues/new?template=topic.md) or [contribute a fix](CONTRIBUTING.md). Original text and code are available under the [MIT license](LICENSE). External references remain under their own terms.
