# 30 days of iOS interview preparation

[Home](README.md) · [Roadmap](ROADMAP.md) · [Question index](QUESTIONS.md) · [Progress](PROGRESS.md)

**Allow 45–75 minutes per day.** Use one small order screen throughout the month. Keep a sketch, tests or working code as evidence. On mock days answer aloud before revealing the example.

Choose your [level](ROADMAP.md) first. For each task, start without notes, open the linked section to check your reasoning and change one constraint. Use the [scoring guide](PROGRESS.md#score-an-answer) before you tick the box. Use the [personal tracker](PROGRESS.md#save-your-place) or copy this checklist into your notes.

[Days 1 to 7](#days-1-to-7) · [Days 8 to 14](#days-8-to-14) · [Days 15 to 21](#days-15-to-21) · [Days 22 to 30](#days-22-to-30)

## Days 1 to 7

**Language and ownership**

- [ ] Day 1 · [Value semantics](guides/swift.md#does-a-copy-freeze-everything) — Copy a basket, edit its nested address and predict both outputs.
- [ ] Day 2 · [Optionals](guides/swift.md#what-does-missing-mean) — Model a free fee, a missing fee and a failed quote. Draw the UI for all three.
- [ ] Day 3 · [Protocol dispatch](guides/swift.md#which-implementation-runs) — Predict which badge prints. Move the method into the protocol requirements and retry.
- [ ] Day 4 · [Object lifetimes](guides/memory.md#draw-the-owners) — Draw the loader graph and show how an escaping closure keeps the screen alive.
- [ ] Day 5 · [Two Sum](guides/arrays.md#two-receipts-add-to-a-refund) — Solve with repeated amounts. Explain why a receipt cannot pair with itself.
- [ ] Day 6 · [Sliding windows](guides/strings.md#longest-stretch-without-repetition) — Trace abba by hand and justify why the left boundary never retreats.
- [ ] Day 7 · [First mock](guides/order-tracking-interview.md#fresher) — Describe the first offline screen. Add one test that distinguishes an empty result from a failed fetch.

**Checkpoint** — Show one failing input for both a Swift model and an algorithm. [Log your score](PROGRESS.md#session-log).

## Days 8 to 14

**Build the screen**

- [ ] Day 8 · [Lifecycle](guides/uikit.md#pick-the-right-lifecycle-callback) — Place setup, refresh and cleanup in callbacks. Explain returning from a cancelled transition.
- [ ] Day 9 · [Cell reuse](guides/uikit.md#reuse-the-view-without-reusing-the-answer) — Render the same meal twice and deliver the older reply last. Guard the final assignment.
- [ ] Day 10 · [State ownership](guides/swiftui.md#find-the-source-of-truth) — Give an editor a draft and a Cancel action. Show why editing the committed value directly fails.
- [ ] Day 11 · [Navigation](guides/swiftui.md#navigate-with-data) — Build a path for a valid link and a deleted record. Explain duplicate delivery.
- [ ] Day 12 · [Accessible totals](guides/accessibility.md#name-the-action-and-its-state) — Specify the expected spoken label, currency and action. Identify what a unit test cannot hear.
- [ ] Day 13 · [Dates and regions](guides/localization.md#preserve-the-appointment) — Convert one pickup instant into two local times. Explain an ambiguous appointment.
- [ ] Day 14 · [UI mock](guides/order-tracking-interview.md#junior) — Explain the reused-cell failure without naming an API first. Add a SwiftUI variation.

**Checkpoint** — Can you explain which state survives a return visit and which state must reset? [Log your score](PROGRESS.md#session-log).

## Days 15 to 21

**Connect the screen**

- [ ] Day 15 · [HTTP contract](guides/networking.md#did-the-request-succeed) — Trace a 503 with an HTML body and a 200 with the wrong order ID.
- [ ] Day 16 · [Actor isolation](guides/concurrency.md#protect-a-decision) — Make a seat claim atomic and explain what still fails across two devices.
- [ ] Day 17 · [Task groups](guides/concurrency.md#limit-the-number-of-children) — Limit outstanding tasks to two and preserve input order. Test an empty list.
- [ ] Day 18 · [Offline sync](guides/persistence.md#synchronize-without-losing-a-draft) — Queue two notes and acknowledge the older one. State the durable recovery rule.
- [ ] Day 19 · [Regression test](guides/testing.md#make-the-bug-deterministic) — Write the two acknowledgement tests. Break the guard and predict the failed assertion.
- [ ] Day 20 · [SOLID](guides/architecture.md#make-solid-observable) — Replace the formatter with one that violates its behavioral contract. Simplify the boundary.
- [ ] Day 21 · [Mid-level mock](guides/order-tracking-interview.md#mid-level) — Defend which update wins and what you do when two equal revisions disagree.

**Checkpoint** — Draw the complete path from tap to saved result, including one late callback. [Log your score](PROGRESS.md#session-log).

## Days 22 to 30

**Operate and defend**

- [ ] Day 22 · [Crash reports](guides/debugging.md#turn-a-crash-into-a-regression-test) — Explain how to find the matching symbols and what evidence to share safely.
- [ ] Day 23 · [Frame pacing](guides/performance.md#start-with-a-trace) — Compare equal averages with different frame intervals. Choose the next instrument.
- [ ] Day 24 · [Session ownership](guides/security.md#keep-a-session-from-returning) — Sign out during refresh. Show how to reject the old response after a new login.
- [ ] Day 25 · [Release recovery](guides/delivery.md#promote-and-recover) — Plan a rollback after a schema change. Separate installed binaries from server switches.
- [ ] Day 26 · [Graph practice](guides/traversal.md#schedule-prerequisites) — Order four dependent tasks and introduce a cycle. Explain the remaining blocked nodes.
- [ ] Day 27 · [Feed design](guides/design.md#a-photo-feed-becomes-a-news-reader) — Sketch pagination, image caching and recovery after an interrupted upload.
- [ ] Day 28 · [Rollout](guides/scale.md#roll-out-without-losing-control) — Design a small pilot with one stopping condition and a fallback for offline clients.

**Checkpoint** — Defend a rollback when the application cannot be downgraded. [Log your score](PROGRESS.md#session-log).

- [ ] Day 29 · [Behavioral rehearsal](guides/behavioral.md#start-with-one-disputed-decision) — Describe a real trade-off. Separate your contribution from the team outcome.
- [ ] Day 30 · [Final mock](guides/order-tracking-interview.md) — Run your target round, one coding exercise and a follow-up under a changed constraint.

**Checkpoint** — Record your weakest explanation and the next exercise that would challenge it. [Log your score](PROGRESS.md#session-log).


## After the last round

Choose your two lowest scores. Try a new [question](QUESTIONS.md) for each tomorrow, then repeat your [level’s mock](guides/order-tracking-interview.md) without notes.

[7 days](7-DAYS.md) · [30 days](30-DAYS.md) · [90 days](90-DAYS.md) · [Home](README.md)
