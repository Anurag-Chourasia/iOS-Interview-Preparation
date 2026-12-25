# Build one feature at a time

[Pick an assignment](https://anurag-chourasia.github.io/iOS-Interview-Preparation/workshop.html#labs) · [Practice the concepts](https://anurag-chourasia.github.io/iOS-Interview-Preparation/questions.html#t28)

Start with the brief on the practice page. Hide the solution until you have a working slice. The package contains eight small reference models and a shared SwiftUI screen with synthetic inputs. No external services or third-party dependencies are required.

## Run the tests

Use a Mac with Xcode and Swift 6.2 or newer. The package targets macOS 14 and iOS 17 or later. From the repository root run these commands.

```sh
cd Practice
swift test
swift test --filter oneSeatTwoBuyers
```

If a cloud-synced workspace adds metadata that prevents test signing, run `swift test --scratch-path "$(mktemp -d)"` to build in a separate temporary directory.

## See the screen

Create a SwiftUI iOS app targeting iOS 17 or later. Add the local Practice folder as a package dependency, link InterviewKit, import InterviewKit in your app entry file and place `PracticeView()` inside its existing WindowGroup. Try loading two pages, typing rapidly, delivering message two before one, and signing out before access completes.

The harness demonstrates model interactions. It uses symbol-name bytes as a deterministic image-loader fixture, a mock token and a tiny local JSON file. It omits real photo decoding, a credential service, a payment provider and a full persistent sync system. Use only fictional data. The expense file assumes a single writer and small inputs. For sustained file work, isolate disk access away from the UI.

## Find the code

- [Package manifest](Package.swift) defines the product and test target.
- [Eight models](Sources/InterviewKit/Labs.swift) own decisions independently of the [SwiftUI screen](Sources/InterviewKit/PracticeView.swift).
- [Behavior tests](Tests/PracticeTests/LabsTests.swift) include controlled suspension, stale results, interrupted sessions and a reproducible actor failure.
- [Modern Swift tests](Tests/PracticeTests/ModernTests.swift) cover transfer, snapshots, SwiftData, macros, property wrappers and opaque results.
- [Pattern tests](Tests/PracticeTests/PatternTests.swift) compare heap output to sorting and demonstrate two deliberately broken assumptions.

## Check the platform assumptions

- Review [SE-0461](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0461-async-function-isolation.md) for async isolation defaults, [SE-0430](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0430-transferring-parameters-and-results.md) for transferring values and [Sendable](https://developer.apple.com/documentation/swift/sendable) for safe sharing.
- Compare [SwiftData](https://developer.apple.com/documentation/swiftdata), [Swift Testing](https://developer.apple.com/documentation/testing), [test parallelization](https://developer.apple.com/documentation/testing/parallelization) and [macro expansion](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/macros/).
- Check [diffable updates](https://developer.apple.com/documentation/uikit/updating-collection-views-using-diffable-data-sources), [RunLoop](https://developer.apple.com/documentation/foundation/runloop), [ScenePhase](https://developer.apple.com/documentation/swiftui/scenephase) and [MetricKit](https://developer.apple.com/documentation/metrickit) against your deployment target.

## Change one thing

1. In the seat test, identify the two lines separated by suspension. Predict why two successful receipts leave negative stock. Keep the gate only in tests. If one participant never arrives, the gate waits indefinitely.
2. In the search test, remove both the generation and cancellation checks after fetching. The earlier result now replaces the current one. Restore the checks before continuing.
3. In the SwiftData test, remove the save before creating a second context. The fresh read should no longer see a committed record. Restore the save and rerun the suite.

The examples are interview exercises. A green result does not verify a physical device, accessibility output or a production integration.
