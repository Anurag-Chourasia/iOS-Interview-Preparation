# 7 days of iOS interview revision

[Home](README.md) · [Roadmap](ROADMAP.md) · [Question index](QUESTIONS.md) · [Progress](PROGRESS.md)

**Allow 45–60 minutes per day.** Use this sprint to expose gaps before an upcoming interview. Spend 10 minutes recalling, 25 minutes solving and the remaining time answering follow-ups.

Choose your [level](ROADMAP.md) first. For each task, start without notes, open the linked section to check your reasoning and change one constraint. Use the [scoring guide](PROGRESS.md#score-an-answer) before you tick the box. Use the [personal tracker](PROGRESS.md#save-your-place) or copy this checklist into your notes.

[Days 1 to 3](#days-1-to-3) · [Days 4 to 7](#days-4-to-7)

## Days 1 to 3

**Find the gaps**

- [ ] Day 1 · [Swift copies](guides/swift.md#does-a-copy-freeze-everything) — Predict the saved basket output. Replace the shared address with a value and explain what changes.
- [ ] Day 2 · [ARC and ownership](guides/memory.md#draw-the-owners) — Draw the menu cycle. Break the delegate and closure edges separately and predict which object survives.
- [ ] Day 3 · [Actor reentrancy](guides/concurrency.md#protect-a-decision) — Explain how two customers see one seat. Move a suspension between checking and claiming and trace both callers.

**Checkpoint** — Give a 60-second explanation of why a weak reference cannot fix a logical race. [Log your score](PROGRESS.md#session-log).

## Days 4 to 7

**Practice under pressure**

- [ ] Day 4 · [UI correctness](guides/uikit.md#reuse-the-view-without-reusing-the-answer) — Reproduce the stale cell bug with the same ID twice. Give the equivalent identity mistake in SwiftUI.
- [ ] Day 5 · [Failures and retries](guides/networking.md#when-is-retry-dangerous) — Explain a checkout timeout. Name one operation safe to retry and one requiring reconciliation.
- [ ] Day 6 · [Timed coding](guides/coding.md) — Solve one unfamiliar exercise in 20 minutes. Trace a duplicate input and explain the space cost.
- [ ] Day 7 · [Mock and debrief](guides/order-tracking-interview.md) — Answer your level’s round, then the next harder follow-up. Finish with one real disagreement and what changed your mind.

**Checkpoint** — Ask a partner to reverse the response order. Can you still justify your fix and name a test? [Log your score](PROGRESS.md#session-log).


## After the last round

Choose your two lowest scores. Try a new [question](QUESTIONS.md) for each tomorrow, then repeat your [level’s mock](guides/order-tracking-interview.md) without notes.

[7 days](7-DAYS.md) · [30 days](30-DAYS.md) · [90 days](90-DAYS.md) · [Home](README.md)
