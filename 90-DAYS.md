# 90 days of iOS interview practice

[Home](README.md) · [Roadmap](ROADMAP.md) · [Question index](QUESTIONS.md) · [Progress](PROGRESS.md)

**Allow 30–60 minutes per day.** Build a pickup feature over twelve weeks, then spend six days interviewing. Every seventh day is a lighter review. A notebook and code traces are enough to begin. Use Xcode for the implementation sessions when available.

Choose your [level](ROADMAP.md) first. For each task, start without notes, open the linked section to check your reasoning and change one constraint. Use the [scoring guide](PROGRESS.md#score-an-answer) before you tick the box. Use the [personal tracker](PROGRESS.md#save-your-place) or copy this checklist into your notes.

[Days 1 to 7](#days-1-to-7) · [Days 8 to 14](#days-8-to-14) · [Days 15 to 21](#days-15-to-21) · [Days 22 to 28](#days-22-to-28) · [Days 29 to 35](#days-29-to-35) · [Days 36 to 42](#days-36-to-42) · [Days 43 to 49](#days-43-to-49) · [Days 50 to 56](#days-50-to-56) · [Days 57 to 63](#days-57-to-63) · [Days 64 to 70](#days-64-to-70) · [Days 71 to 77](#days-71-to-77) · [Days 78 to 84](#days-78-to-84) · [Days 85 to 90](#days-85-to-90)

## Days 1 to 7

**Week 1 · Model the basket**

- [ ] Day 1 · [Copy a basket](guides/swift.md#does-a-copy-freeze-everything) — Predict which fields are independent. Draw two boxes and the shared address.
- [ ] Day 2 · [Missing information](guides/swift.md#what-does-missing-mean) — Write states for loading, free delivery, unavailable and quoted. Give each a display rule.
- [ ] Day 3 · [Capture a callback](guides/swift.md#who-keeps-the-screen-alive) — Remove the weak capture in the demonstration. Trace the ownership change.
- [ ] Day 4 · [Choose a dispatch rule](guides/swift.md#which-implementation-runs) — Compare a protocol requirement with an extension-only method using the same caller.
- [ ] Day 5 · [Typed IDs](guides/swift.md#which-type-information-matters) — Prevent a driver ID from reaching a receipt function. Identify the unsafe decoding boundary.
- [ ] Day 6 · [Recover from errors](guides/swift.md#how-should-failures-travel) — Trace defer on success and failure. Explain what information try? would discard.
- [ ] Day 7 · [Review](guides/order-tracking-interview.md#fresher) — Explain why an empty screen cannot invent an order status.

**Checkpoint** — Explain which values are missing and which are shared. [Log your score](PROGRESS.md#session-log).

## Days 8 to 14

**Week 2 · Write and explain algorithms**

- [ ] Day 8 · [Hash table](guides/arrays.md#two-receipts-add-to-a-refund) — Show why one 7 cannot make 14. Add the second 7 and trace the lookup.
- [ ] Day 9 · [Best run](guides/arrays.md#best-uninterrupted-stretch) — Use an all-negative list and explain why a zero default fails.
- [ ] Day 10 · [Intervals](guides/arrays.md#merge-booking-intervals) — Merge overlapping bookings. Change the input to adjacent half-open bookings.
- [ ] Day 11 · [Binary search](guides/arrays.md#find-the-earliest-match) — Find the earliest duplicate and handle an insertion after the final item.
- [ ] Day 12 · [Unicode](guides/strings.md#reverse-a-display-name) — Reverse an emoji and a combining mark. Define the unit you are reversing.
- [ ] Day 13 · [Window invariant](guides/strings.md#longest-stretch-without-repetition) — Trace the dictionary and left edge through abba.
- [ ] Day 14 · [Review](guides/coding.md) — Solve a different array problem aloud. State the baseline and justify the improvement.

**Checkpoint** — Can you trace a counterexample without a compiler? [Log your score](PROGRESS.md#session-log).

## Days 15 to 21

**Week 3 · Own the lifetime**

- [ ] Day 15 · [Ownership graph](guides/memory.md#draw-the-owners) — Find both routes from loader to screen and break each independently.
- [ ] Day 16 · [Observe allocations](guides/memory.md#separate-a-leak-from-a-peak) — Describe which counts should fall after dismissal and which can stay high.
- [ ] Day 17 · [Images](guides/memory.md#budget-the-pixels) — Estimate decoded memory for a 4000 × 3000 bitmap and propose a smaller representation.
- [ ] Day 18 · [Cache eviction](guides/memory.md#decide-what-can-disappear) — Evict every preview. Explain why reopening still works and where duplicate downloads start.
- [ ] Day 19 · [KVO](guides/runtime.md#observe-the-write) — Invalidate the observation token early and predict the model value and callback history.
- [ ] Day 20 · [Interoperability](guides/runtime.md#cross-the-language-boundary) — Sketch both language import directions and one API that needs an adapter.
- [ ] Day 21 · [Review](guides/debugging.md#explain-the-slowdown) — Explain how you would distinguish a leak, a warm cache and a temporary peak.

**Checkpoint** — Name the evidence that would disprove your diagnosis. [Log your score](PROGRESS.md#session-log).

## Days 22 to 28

**Week 4 · Build UIKit**

- [ ] Day 22 · [Controller lifecycle](guides/uikit.md#pick-the-right-lifecycle-callback) — Choose when to install constraints and when to refresh an address.
- [ ] Day 23 · [Layout](guides/uikit.md#give-the-price-room) — Assign horizontal priorities to the price and title. Explain when priorities are insufficient.
- [ ] Day 24 · [Hit testing](guides/uikit.md#trace-the-touch) — Calculate the visible but untappable portion of the button. Repair the hierarchy.
- [ ] Day 25 · [Reuse](guides/uikit.md#reuse-the-view-without-reusing-the-answer) — Deliver callbacks for visits 42, 51 and 42 out of order.
- [ ] Day 26 · [Refresh](guides/uikit.md#coordinate-refresh-and-navigation) — Draw who owns the spinner after a second refresh supersedes the first.
- [ ] Day 27 · [Transitions](guides/uikit.md#animate-the-right-state) — Plan an interactive dismissal cancelled halfway through.
- [ ] Day 28 · [Review](guides/order-tracking-interview.md#junior) — Explain why cancellation alone does not protect the next cell configuration.

**Checkpoint** — Explain why the wrong view received the right data. [Log your score](PROGRESS.md#session-log).

## Days 29 to 35

**Week 5 · Build SwiftUI**

- [ ] Day 29 · [Identity](guides/swiftui.md#a-description-with-an-identity) — Insert a row above an active edit. Compare positional and stable IDs.
- [ ] Day 30 · [Draft ownership](guides/swiftui.md#find-the-source-of-truth) — Implement Save and Cancel without leaking cancelled changes into the shared model.
- [ ] Day 31 · [Layout](guides/swiftui.md#make-the-layout-explain-itself) — Swap padding and background. Sketch both results before opening a preview.
- [ ] Day 32 · [Navigation](guides/swiftui.md#navigate-with-data) — Handle a valid deep link, an unauthorized account and a duplicate tap.
- [ ] Day 33 · [Animations](guides/swiftui.md#animate-change-without-losing-meaning) — Animate an insertion while respecting Reduce Motion.
- [ ] Day 34 · [Async loading](guides/swiftui.md#explain-a-flickering-list) — Switch the selected order during a load and reject stale state.
- [ ] Day 35 · [Review](guides/swiftui.md#cross-the-uikit-boundary) — Describe how to embed the feature in UIKit with one navigation owner.

**Checkpoint** — Name exactly what owns the edit after navigation. [Log your score](PROGRESS.md#session-log).

## Days 36 to 42

**Week 6 · Include more customers**

- [ ] Day 36 · [Presentation](guides/interface.md#decide-whether-to-interrupt) — Choose between a sheet, push and alert for three editing decisions.
- [ ] Day 37 · [Spoken output](guides/accessibility.md#name-the-action-and-its-state) — Specify the amount, role and action a customer should hear for a refund.
- [ ] Day 38 · [Focus](guides/accessibility.md#choose-the-stops-and-their-order) — Group a row without hiding its Edit control. Explain focus after deletion.
- [ ] Day 39 · [Dynamic Type](guides/accessibility.md#let-content-grow) — Try the largest text size or sketch its layout. Identify which constraints must change.
- [ ] Day 40 · [Translation](guides/localization.md#give-translators-a-complete-thought) — Give translators two meanings of Order and a pluralized count with context.
- [ ] Day 41 · [Time zones](guides/localization.md#preserve-the-appointment) — Compare tomorrow at the same time with adding 24 hours across a clock change.
- [ ] Day 42 · [Review](guides/accessibility.md#test-a-complete-purchase) — Walk through checkout without relying on sight, color or a swipe-only action.

**Checkpoint** — Which checks require a person using a device? [Log your score](PROGRESS.md#session-log).

## Days 43 to 49

**Week 7 · Coordinate asynchronous work**

- [ ] Day 43 · [Reentrancy](guides/concurrency.md#protect-a-decision) — Hold the last seat across two claim attempts and identify the decision boundary.
- [ ] Day 44 · [Queues](guides/concurrency.md#know-what-waits) — Draw a deadlock between two queues. Break one waiting dependency.
- [ ] Day 45 · [Operations](guides/concurrency.md#model-dependencies) — Cancel the prerequisite and explain why dependent work can still start.
- [ ] Day 46 · [Task groups](guides/concurrency.md#limit-the-number-of-children) — Return results in input order with bounded work and one cancelled child.
- [ ] Day 47 · [Continuations](guides/concurrency.md#bridge-one-answer-or-many) — Draw two completion paths and ensure exactly one can resume the waiter.
- [ ] Day 48 · [Streams](guides/rxswift.md#how-many-answers-should-arrive) — Trace a single value followed by silence, completion or another value.
- [ ] Day 49 · [Review](guides/order-tracking-interview.md#mid-level) — Distinguish the newest request from the freshest server snapshot.

**Checkpoint** — Where can work interleave despite isolation? [Log your score](PROGRESS.md#session-log).

## Days 50 to 56

**Week 8 · Save and synchronize**

- [ ] Day 50 · [HTTP](guides/networking.md#did-the-request-succeed) — Separate transport, status, decoding and identity errors with one fixture each.
- [ ] Day 51 · [Retry](guides/networking.md#when-is-retry-dangerous) — Describe how a stable operation ID prevents an accidental second purchase.
- [ ] Day 52 · [Storage](guides/persistence.md#choose-the-smallest-durable-home) — Choose where to store a preference, a draft, a thumbnail and a credential.
- [ ] Day 53 · [Context save](guides/persistence.md#understand-the-stack) — Compare a pending insert with a saved record visible to a second reader.
- [ ] Day 54 · [Migration](guides/persistence.md#survive-a-version-change) — Split one free-form note into fields while preserving ambiguous records.
- [ ] Day 55 · [Outbox](guides/persistence.md#synchronize-without-losing-a-draft) — Trace a restart between local commit and remote acknowledgement.
- [ ] Day 56 · [Review](guides/notifications.md#plan-for-missing-delivery) — Recover the latest order status when a background notification never arrives.

**Checkpoint** — What survives a restart without a connection? [Log your score](PROGRESS.md#session-log).

## Days 57 to 63

**Week 9 · Prove correctness**

- [ ] Day 57 · [TDD](guides/testing.md#make-the-bug-deterministic) — Write a test for a stale reply and a second for a valid reply.
- [ ] Day 58 · [Network doubles](guides/testing.md#replace-the-smallest-dependency) — Return a refusal with malformed content and assert the intended error.
- [ ] Day 59 · [Durability](guides/testing.md#check-the-storage-boundary) — Reopen a temporary SQLite store and compare with an in-memory check.
- [ ] Day 60 · [Debugger](guides/debugging.md#stop-on-the-interesting-event) — Pick a conditional breakpoint and explain when inspecting an expression can change behavior.
- [ ] Day 61 · [View hierarchy](guides/debugging.md#follow-the-missing-view) — Differentiate a hidden label from a broken constraint.
- [ ] Day 62 · [Frame trace](guides/performance.md#start-with-a-trace) — Choose the instrument for a hitch with a quiet CPU.
- [ ] Day 63 · [Review](guides/order-tracking-interview.md#senior) — Present migration evidence and a safe recovery plan for older clients.

**Checkpoint** — Which test would fail if you removed the fix? [Log your score](PROGRESS.md#session-log).

## Days 64 to 70

**Week 10 · Protect and ship**

- [ ] Day 64 · [Storage policy](guides/security.md#decide-what-a-lock-protects) — Choose when a credential must be available. Explain the locked-device trade-off.
- [ ] Day 65 · [Session race](guides/security.md#keep-a-session-from-returning) — Prevent a delayed refresh from reviving an old account.
- [ ] Day 66 · [Unknown payment](guides/fintech.md#survive-an-unknown-outcome) — Draw the states after a timeout and identify who decides the result.
- [ ] Day 67 · [Signing](guides/distribution.md#identify-the-build) — Explain why a valid developer build can fail during distribution.
- [ ] Day 68 · [Purchase recovery](guides/distribution.md#separate-payment-from-access) — Simulate a duplicate verified transaction and a restart before completion.
- [ ] Day 69 · [Build identity](guides/delivery.md#trace-the-artifact) — Track an approved revision through tests, archive and promotion.
- [ ] Day 70 · [Review](guides/delivery.md#promote-and-recover) — Explain how to stop a bad release when the binary is already installed.

**Checkpoint** — What prevents a duplicate charge after a crash? [Log your score](PROGRESS.md#session-log).

## Days 71 to 77

**Week 11 · Extend the system**

- [ ] Day 71 · [Substitution](guides/architecture.md#make-solid-observable) — Design a formatter that compiles but violates the caller’s promise.
- [ ] Day 72 · [Modules](guides/architecture.md#draw-module-boundaries) — Draw the smallest feature extraction without circular imports.
- [ ] Day 73 · [Widget](guides/features.md#schedule-a-widget) — Decide which updates are predictable and which require new data.
- [ ] Day 74 · [Photo feed](guides/design.md#a-photo-feed-becomes-a-news-reader) — Handle overlapping pages, stale media and a revoked private post.
- [ ] Day 75 · [Messaging](guides/design.md#a-message-becomes-a-call) — Compare message delivery, live calls and replayable video under packet loss.
- [ ] Day 76 · [Experiments](guides/scale.md#design-an-experiment-you-can-interpret) — Choose a success metric and a guardrail for a faster checkout.
- [ ] Day 77 · [Review](guides/order-tracking-interview.md#staff) — Negotiate a compatible contract with a platform that cannot migrate this quarter.

**Checkpoint** — Which guarantees must match across platforms? [Log your score](PROGRESS.md#session-log).

## Days 78 to 84

**Week 12 · Practice harder cases**

- [ ] Day 78 · [Cycles](guides/traversal.md#find-a-loop-and-its-entrance) — Show why equal node names cannot prove a cycle. Locate its entrance.
- [ ] Day 79 · [Grid traversal](guides/traversal.md#count-islands) — Count islands and change the connectivity rule to include diagonals.
- [ ] Day 80 · [Dynamic programming](guides/state.md#pay-with-the-fewest-coins) — Find the smallest payment for six and explain the failure of greedy selection.
- [ ] Day 81 · [Sliding maximum](guides/state.md#largest-value-in-the-last-k-readings) — Trace two equal readings with different expiry times.
- [ ] Day 82 · [Review](guides/quality.md#decide-what-to-simplify) — Defend or reject a refactor that removes a named error case.
- [ ] Day 83 · [Data lifecycle](guides/scale.md#account-for-every-copy-of-data) — Trace one deletion request through queues, backups and third parties.
- [ ] Day 84 · [Review](guides/order-tracking-interview.md#principal) — Propose one shared capability, its operating cost and when to stop funding it.

**Checkpoint** — Defend a trade-off by naming the cost of the alternative. [Log your score](PROGRESS.md#session-log).

## Days 85 to 90

**Final six days · Interview rehearsal**

- [ ] Day 85 · [Timed implementation](guides/coding.md) — Pick an unseen problem. Solve, test and explain the time and space costs in 30 minutes.
- [ ] Day 86 · [Disagreement](guides/behavioral.md#start-with-one-disputed-decision) — Give a two-minute example with an alternative, personal decision and verified result.
- [ ] Day 87 · [Whiteboard](guides/design.md#a-product-search-becomes-a-checkout) — Draw checkout across two devices. Introduce a timeout and a conflicting edit.
- [ ] Day 88 · [Incident response](guides/scale.md#roll-out-without-losing-control) — Explain which cohort to pause and how to verify that a rollback worked.
- [ ] Day 89 · [Evidence](guides/behavioral.md#practice-three-harder-prompts) — Answer one mistake and one mentoring prompt. Separate your contribution from the team’s work.
- [ ] Day 90 · [Final interview](guides/order-tracking-interview.md) — Return to your level’s mock with no notes. Ask a partner to change the constraint and score the revised answer.

**Checkpoint** — Compare your first explanation with today’s. Pick two unresolved questions and schedule another attempt. [Log your score](PROGRESS.md#session-log).


## After the last round

Choose your two lowest scores. Try a new [question](QUESTIONS.md) for each tomorrow, then repeat your [level’s mock](guides/order-tracking-interview.md) without notes.

[7 days](7-DAYS.md) · [30 days](30-DAYS.md) · [90 days](90-DAYS.md) · [Home](README.md)
