# iOS Interview Preparation Roadmap

Use this as a flexible route through iOS interview preparation. Role titles vary between companies, so treat the stages as a guide to the depth of responsibility rather than a universal hiring ladder.

## Choose a starting stage

| Stage | What you should be able to show | Practice focus |
|---|---|---|
| Fresher | You can explain basic Swift and build a small working app with guidance. | Value and reference types, optionals, collections, functions, simple views, navigation, HTTP basics, and small coding problems. |
| Junior | You can own a small feature, explain its data flow, and handle common failures. | UIKit or SwiftUI fundamentals, persistence, loading and error states, accessibility basics, unit tests, debugging, and arrays, strings, maps, and sets. |
| Mid-level | You can deliver a feature across layers and make reliable trade-offs. | Concurrency, cancellation, architecture boundaries, networking, persistence, testing strategy, performance measurement, and common trees and graph patterns. |
| Senior | You can lead a feature through design, delivery, operation, and change. | API and module boundaries, migrations, failure recovery, security, observability, performance, mentoring, and system design under constraints. |
| Staff | You can improve technical outcomes across teams and services. | Cross-team architecture, migration plans, platform strategy, reliability and cost trade-offs, technical influence, and risk reduction. |
| Principal | You can shape long-term technical direction across an organization. | System-wide constraints, sequencing, investment decisions, platform evolution, organizational alignment, and clear communication of uncertainty. |

## Pick a first session

- **Fresher** — predict the [saved basket](guides/swift.md#does-a-copy-freeze-everything) output, try [Two Sum](guides/arrays.md#two-receipts-add-to-a-refund), then describe the [first offline screen](guides/order-tracking-interview.md#fresher).
- **Junior** — investigate [cell reuse](guides/uikit.md#reuse-the-view-without-reusing-the-answer), [test a stale reply](guides/testing.md#make-the-bug-deterministic) and [check the total with VoiceOver](guides/accessibility.md).
- **Mid-level** — fix the [last seat race](guides/concurrency.md), explain the [offline outbox](guides/persistence.md#synchronize-without-losing-a-draft) and debug [an intermittent failure](guides/debugging.md).
- **Senior** — plan a [migration](guides/persistence.md#survive-a-version-change), diagnose [a hitch](guides/performance.md) and explain your [release fallback](guides/delivery.md#promote-and-recover).
- **Staff** — propose [module boundaries](guides/architecture.md#draw-module-boundaries), agree on [cross-platform behavior](guides/scale.md#align-platforms-without-copying-screens) and rehearse a disagreement.
- **Principal** — compare [system constraints](guides/design.md), evaluate [a rollout](guides/scale.md) and make the [platform investment decision](guides/order-tracking-interview.md#principal).

At any level, alternate [coding drills](guides/coding.md) with a [behavioral rehearsal](guides/behavioral.md). Revisit language and debugging fundamentals whenever an explanation depends on an assumption you cannot defend.

## Work through these passes

### 1. Build the language base

Start with the [saved basket exercise](guides/swift.md). Learn Swift value semantics, optionals, protocols, generics, error handling, closures, memory ownership, and concurrency. For each topic, explain one benefit, one failure mode, and one choice you would make in an app.

### 2. Build the app base

Choose UIKit, SwiftUI, or both based on the role. Practice view lifecycle and identity, state ownership, navigation, accessibility, localization, networking, persistence, and app lifecycle behavior. Build one small feature that loads, displays, edits, and saves data.

### 3. Practice coding problems

Pick a problem from the [coding index](guides/coding.md). For each problem, restate the input and output, clarify assumptions, describe a baseline, state the optimized solution’s invariant, trace a small input, and name time and space costs. Practice arrays, strings, hashing, two pointers, stacks, queues, trees, graphs, heaps, backtracking, and dynamic programming.

### 4. Explain design decisions

Take one feature and describe its data flow, ownership, failure states, testing seams, and migration path. For senior and above, add team boundaries, rollout strategy, observability, and operational recovery.

### 5. Run mock interviews and close gaps

Answer aloud without reading. Mark where the explanation becomes vague, where assumptions were missed, or where trade-offs were not stated. Revisit those topics and repeat with a new example.

## Weekly cadence

Choose a sustainable schedule. A useful cycle is two learning sessions, two timed practice sessions, one design or project session, and one review session. Shorten or extend the cycle to fit the time available. Keep one rest day so the plan remains usable.

## Project evidence by stage

- **Fresher and junior** — a small app with a clear README, loading and error states, accessibility labels, and a few focused tests.
- **Mid-level** — a feature with a testable domain boundary, cancellation-aware networking, persistence, and a documented trade-off.
- **Senior** — a feature with migration and rollback considerations, observability, performance evidence, and a failure-recovery story.
- **Staff and principal** — a design proposal that maps stakeholders and constraints, evaluates options, phases delivery, and defines measures of success.

Projects demonstrate reasoning and follow-through. They do not replace fundamentals or guarantee a hiring outcome.

## Official references

- [The Swift Programming Language](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/)
- [Swift concurrency](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/)
- [Swift Evolution proposals](https://github.com/swiftlang/swift-evolution)
- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [SwiftUI documentation](https://developer.apple.com/documentation/swiftui)
- [UIKit documentation](https://developer.apple.com/documentation/uikit)
- [URLSession documentation](https://developer.apple.com/documentation/foundation/urlsession)
- [Apple testing documentation](https://developer.apple.com/documentation/testing)
- [XCTest documentation](https://developer.apple.com/documentation/xctest)

## Revisit the plan when

- The target role emphasizes a different platform area or coding language.
- A mock interview exposes a repeated gap.
- A project reveals missing practical experience.
- Swift or Apple platform behavior has changed since a guide was reviewed.
