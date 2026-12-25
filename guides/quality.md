# Review a change that makes checkout shorter

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#code-quality)

A pull request replaces three error cases with one optional. It removes 35 lines. **Would you approve it?** First ask what the caller does with each error. If a missing quote prompts a refresh and a declined order stops submission, merging the states changes behavior.

## Review the promise

Use the [order notice example](architecture.md#make-solid-observable) to explain SOLID through one concrete code review.

| Principle | What the reviewer asks |
|---|---|
| Single responsibility | Can a copywriter change wording without touching routing or storage? |
| Open/closed | Can a new channel reuse the existing order lookup and validation? |
| Liskov substitution | Does every replacement preserve the destination and failure contract? |
| Interface segregation | Why must the preview implement a delete method just to read one order? |
| Dependency inversion | Can the domain state the capability it needs without importing the vendor SDK? |

**Can a change satisfy one principle and still be bad?** A new protocol for every two-line function can make substitution possible while multiplying navigation overhead. Identify a likely change or test boundary. Keep behavior that must evolve together easy to find.

```swift
enum Quote: Equatable {
    case pending
    case available(pence: Int)
    case declined
}

func action(_ quote: Quote) -> String {
    switch quote {
    case .pending: return "Refresh"
    case .available: return "Confirm"
    case .declined: return "Choose another option"
    }
}
assert(action(.available(pence: 0)) == "Confirm")
assert(action(.pending) != action(.declined))
```

**What is still missing?** The enum permits negative prices. A validated money type may be appropriate if the domain forbids them. The strings are illustrative. A real view should localize its presentation.

## Decide what to simplify

**How do DRY, KISS and YAGNI interact?** DRY asks for one authoritative representation of a rule. KISS favors the simplest design that meets the actual constraints. YAGNI challenges speculative features. Two equal numbers can represent unrelated policies. A delivery limit and a loyalty threshold might both be 50 today and change independently tomorrow.

**What smells deserve attention?** Repeated fixes in multiple places, boolean combinations that permit impossible states, dependencies hidden inside global access and functions that mix I/O with policy. Treat each as a clue. A long table of explicit regulatory cases may be clearer than a compact expression.

**When is a change a refactor?** When externally observable behavior stays the same. Capture existing behavior with tests, change one boundary at a time and run the same checks. Isolate a policy change in a separate reviewable step. Include error mapping, ordering, cancellation and accessibility output among the behaviors you preserve.

```swift
func previous(_ available: Bool, _ expired: Bool) -> Bool {
    if !available { return false }
    if expired { return false }
    return true
}
func revised(_ available: Bool, _ expired: Bool) -> Bool {
    available && !expired
}
for available in [true, false] {
    for expired in [true, false] {
        assert(previous(available, expired) == revised(available, expired))
    }
}
```

This exhausts the two Boolean inputs. It says nothing about a future implementation that computes those inputs with side effects. A shorter expression earns approval through a preserved contract.

## Pay down the right debt

**Is every imperfection technical debt?** Prioritize choices that impose recurring work or risk. A temporary duplicated parser becomes expensive when every API update requires two fixes. Capture the affected workflow, observed cost, owner, proposed change and evidence that it worked.

**When should I refactor?** Reduce immediate risk when a feature is already changing that area. For a larger migration, identify one reversible slice and a retirement condition for the old path. Avoid mixing a broad rename with a critical behavioral fix.

**How does pair programming differ from review?** In pairing one person drives the change and the other checks assumptions and edge cases. Rotate roles. In review, another reader evaluates the proposed change against the contract and evidence. Pair on uncertain behavior and still document decisions for people outside the session.

**What would a useful review comment say?** “Cancelling the request after account switch still lets a queued callback update the new account. Compare the session generation immediately before applying the result. Can we add a test that releases the old reply last?” This identifies impact, an alternative and a falsifiable check. Label preferences separately from correctness concerns.

## Automate the mechanical parts

**What belongs in a convention?** Agreement on naming, access control defaults, formatting, file organization and common error patterns helps a reader find behavior. Document rules that solve recurring confusion. Use a formatter for layout and [SwiftLint](https://github.com/realm/SwiftLint) for selected enforceable checks. Pin the tool version, share configuration and make CI match local commands.

**What if the first lint run finds thousands of issues?** Separate mechanical changes from functional work. Adopt a baseline or narrow initial rules, prevent new regressions and retire exceptions with an owner. A blanket suppression can make the warning count look perfect while the underlying problems remain.

## Document what callers can rely on

**What belongs in Quick Help?** Put a concise summary and caller-facing preconditions, parameter units, result meaning, errors and side effects in a Swift documentation comment. Option-click a symbol in Xcode to inspect the rendered Quick Help. Reserve ordinary comments for constraints a reader cannot infer.

```swift
/// Returns the remaining whole seconds in a reservation.
///
/// - Parameters:
///   - deadline: Expiry in seconds since the same origin as now.
///   - now: Current time in seconds. Both inputs must be nonnegative.
/// - Returns: Zero once the deadline has passed.
func remaining(deadline: Int, now: Int) -> Int {
    precondition(deadline >= 0 && now >= 0)
    return max(0, deadline - now)
}
assert(remaining(deadline: 15, now: 15) == 0)
assert(remaining(deadline: 15, now: 18) == 0)
```

**When would you delete a comment?** Delete a narration of the next line. Keep a reason such as “The gateway may redeliver a completed transaction after reconnect”. Link to a durable decision record when a workaround is temporary. A README should help someone choose a starting point, run an example, understand limitations and report a problem.

## Leave a usable history

**How should a commit read?** Keep one coherent change and its tests together. Use a descriptive subject such as `fix(checkout): ignore confirmations from an older session`. A semantic prefix identifies intent to humans and automation. The body should explain the failure, trade-off and verification where those are not obvious.

**How should branches work?** Prefer short-lived branches from a protected integration branch when the team can integrate frequently. Use a release branch when maintaining multiple supported versions requires it. Track fixes across branches and verify the artifact tied to the release tag. Long-lived divergence makes the next merge a separate project.

Practice reviewing the [stale acknowledgement tests](testing.md#make-the-bug-deterministic). Identify one change you would block and one you would leave as an optional suggestion.

---

**Check yourself** — A shorter function collapses pending and declined into nil. Which caller behavior could change?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Security](security.md) · [Next · CI and delivery](delivery.md)
