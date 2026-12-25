# One order, six interview rounds

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#mock-interview)

A customer opens order 42. The restaurant marks it ready. The phone goes offline, then shows “Preparing” again. Walk through the same incident at increasing levels of responsibility.

Pick one round. Spend five minutes explaining your decision aloud. Have a partner read the follow-up before you open the answer.

## Fresher

**What should the screen show before the first response?** The designer suggests making the default status “Preparing”.

**Follow-up** — The network fails. What can you honestly tell the customer?

<details>
<summary>Compare your answer</summary>

A blank row in the kitchen register tells us nothing about whether the cook has started. Model loading, a known status, and failure separately. If the request fails without a saved status, show that the status is unavailable and offer a retry. If a saved status exists, label it with its last update time.

Try drawing the UI for a first launch offline and a second launch offline. If both screens show “Preparing”, you have invented information in at least one of them.

</details>

## Junior

**A reused cell displays the wrong order. Where would you look?**

**Follow-up** — You already cancel the request on reuse. How can it still happen?

<details>
<summary>Compare your answer</summary>

Trace the order ID from configuration to the final UI assignment. The old request may have queued its completion before cancellation. Reset stale content during configuration and give every configuration a fresh token. On the main actor, compare that token immediately before applying the result.

Try displaying 42, then 51, then 42 again. Return the first response last. Checking only the order ID accepts the wrong response. A new token distinguishes the two visits.

</details>

## Mid-level

**Two sources report different statuses for the same order. Which wins?**

**Follow-up** — A push notification arrives after a refresh. Is it newer?

<details>
<summary>Compare your answer</summary>

A courier can deliver yesterday’s letter today. Ask whether the server assigns a monotonically increasing revision per order. A screen token identifies the current request. A server revision identifies the current data.

| Arrival | Revision | Status | Decision |
|---|---|---|---|
| Saved snapshot | 7 | Preparing | Show as saved |
| Refresh | 9 | Ready | Replace 7 |
| Delayed event | 8 | Preparing | Ignore |
| Duplicate | 9 | Ready | Keep 9 |

If equal revisions disagree, record the inconsistency and reconcile with the authoritative service. If events carry partial changes, a gap can require a full refresh. Without comparable revisions, use pushes as hints to refresh.

</details>

## Senior

**How would you ship the fix to clients with old cached records?**

**Follow-up** — Halfway through rollout, the new endpoint starts returning malformed revisions.

<details>
<summary>Compare your answer</summary>

Keep the previous reader during migration. Treat legacy records as having unknown freshness. Preserve useful saved data while requesting a validated snapshot. Apply the status and revision together in one storage transaction scoped to account and order.

Compare time to a confirmed status, unexpected reversions, refresh errors and request volume across versions. Pause expansion if data quality worsens. Fall back to snapshot refresh while preserving the last valid revision. A rollback that discards the revision can reintroduce the original bug.

</details>

## Staff

**iOS, Android and support show different statuses. Who owns the fix?**

**Follow-up** — Android cannot migrate this quarter.

<details>
<summary>Compare your answer</summary>

Have the service owner define revision scope, snapshot semantics and how gaps are resolved. Agree on shared examples with support and both mobile teams. Include cancellation, duplicate events, corrections and sign-out during refresh. Each client team runs the same cases against its own implementation.

Start with an additive payload. Keep old clients working, pilot on one platform and monitor disagreement by client version. Name an owner for retiring the old contract once remaining clients have a supported path. Requiring simultaneous releases gives the slowest migration control of every team’s schedule.

</details>

## Principal

**Should the company fund a shared synchronization platform?**

**Follow-up** — Three teams report similar incidents. One handles irreversible operations.

<details>
<summary>Compare your answer</summary>

First compare incident frequency, customer impact and duplicated maintenance with the cost of operating a platform. A shared revision contract and example fixtures may solve the recurring read problem. A command that creates an order needs separate guarantees for retries, deduplication and reconciliation.

Pilot the shared read contract with two teams. Track time to integrate, stale displays and extra network calls. Expand if both teams see fewer incidents at acceptable cost. Stop if supporting different data models forces every client to bypass the shared code. Document who funds maintenance and what would change the decision.

</details>

## Debrief

Write down one assumption you changed, one counterexample that changed it and one observation that would prove your fix failed. For a behavioral round, describe a real incident you handled and identify your own decision, the disagreement and the outcome. Keep this fictional exercise separate from your work history.

Return to the [roadmap](../ROADMAP.md) or practice [networking](networking.md).

---

**Check yourself** — What new constraint would make your answer fail? Explain the change without reopening the suggested answer.

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Behavioral interview](behavioral.md) · [Choose another question](../QUESTIONS.md)
