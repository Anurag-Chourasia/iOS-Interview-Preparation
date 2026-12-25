# RxSwift through a delivery screen

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#rxswift)

An order screen has a tracking feed, a search field and a retry button. You have five minutes to explain why it sometimes shows old data. Start by drawing what each subscriber sees.

The independent Swift examples use RxSwift 6.10.2. Run each in a target that links RxSwift. The UIKit discussion also uses RxCocoa.

## Who can change the screen?

**What makes this reactive?** A tap handler could read the current order and set a label once. In a reactive design you describe how each new status becomes label text, then subscribe for as long as that label needs updates. RxSwift gives you types and operators for expressing that relationship.

An observable is the feed. An observer receives its values and any terminal event. A subject plays both roles. Think of a station announcer with a microphone and an audience. Giving every passenger the microphone would let anyone announce a departure or shut down the broadcast. Keep the subject private and expose an observable.

**What should a passenger arriving late hear?** For an active stream, choose by replay behavior.

| Subject | What a new subscriber gets | Example |
|---|---|---|
| PublishSubject | Future events | Button taps |
| BehaviorSubject | The current value, starting from a required seed | Selected delivery address |
| ReplaySubject | Buffered history, then future values | Last three tracking updates |
| AsyncSubject | The last value on successful completion, if any | Final result of a finite process |

A socket that never completes makes an awful source for an AsyncSubject. A replay buffer without a bound can retain the whole trip.

**What does an operator change?** Predict the values before running this example. The filter drops invalid estimates. The map converts the remaining numbers to text. Neither step starts a network call.

```swift
import RxSwift

let estimates = PublishSubject<Int>()
var labels: [String] = []
let link = estimates.asObservable()
    .filter { $0 >= 0 }
    .map { "\($0) min" }
    .distinctUntilChanged()
    .subscribe(onNext: { labels.append($0) })

[4, 4, -1, 4, 2, 4].forEach { estimates.onNext($0) }
link.dispose()
estimates.onNext(1)
assert(labels == ["4 min", "2 min", "4 min"])
```

**Why did the third 4 disappear?** The negative estimate never reached the duplicate check. Move that check before the filter and the negative value separates two fours. Operator order changes what counts as adjacent.

## Which result wins?

**Why can a slow search overwrite a fast one?** Mapping text to a request produces a sequence of sequences. With `flatMap`, each active request can contribute a result. With `flatMapLatest`, only the currently selected inner sequence can deliver new results through the switch.

```swift
import RxSwift

let queries = PublishSubject<String>()
let short = PublishSubject<String>()
let long = PublishSubject<String>()
var screen: [String] = []
let token = queries.flatMapLatest { $0 == "p" ? short : long }
    .subscribe(onNext: { screen.append($0) })
queries.onNext("p")
queries.onNext("pie")
long.onNext("Pie shop")
short.onNext("Pasta shop")
assert(screen == ["Pie shop"])
token.dispose()
```

**Try changing one word.** Replace `flatMapLatest` with `flatMap`. Both shops arrive, pie first. Switching a radio station changes what you hear. The other station can keep broadcasting. Disposing an order submission cannot promise that the restaurant stopped cooking.

**What if the field is cleared?** Filtering out empty text before the switch leaves the previous search active. Map empty text to an immediate empty result inside the switch. If you debounce upstream, the switch only learns about a change after the quiet period. Invalidate an old selection immediately when that delay matters.

## Which events belong together?

| Question | Choice | Counterexample |
|---|---|---|
| Show refreshes triggered by taps or reconnects | Merge both triggers into one stream | A tap and reconnect can start two refreshes |
| Pair the first ticket with the first receipt, then the second with the second | Zip by position | A missing receipt shifts every later pair. Join by ID when identity matters |
| Recalculate the fee when either destination or basket changes | Combine latest values | Until both have emitted, there is no first calculation |
| Wait until the user pauses typing | Debounce | Continuous typing can keep postponing the search |
| Accept the first tap and ignore the rest for a short interval | Throttle with `latest: false` | A second tap after the interval can still create a duplicate order |

**Follow-up** — Does suppressing taps guarantee one order? No. A request can succeed while its response is lost. Reconcile the original operation using a stable request ID and server support before creating another order.

## How many answers should arrive?

Think of a locker with one compartment. Its size tells you how many parcels fit. It says nothing about when the courier will arrive.

- A `Single` can succeed with one value or fail. Use it for a required receipt.
- A `Maybe` can also finish empty. Use it when a cache miss is ordinary.
- A `Completable` can finish successfully without a value or fail. Use it to acknowledge clearing the cache.

**The source already sent 42. Why is the handler still waiting?**

```swift
import RxSwift

let updates = PublishSubject<Int>()
var received = [Int]()
let subscription = updates.asSingle().subscribe(onSuccess: { received.append($0) })
updates.onNext(42)
assert(received.isEmpty)
updates.onCompleted()
assert(received == [42])
```

Completion proves there was exactly one value. Add an `onFailure` handler to observe the error cases.

| Events | Outcome of `asSingle()` |
|---|---|
| Complete immediately | `RxError.noElements` |
| 42, then complete | Success with 42 |
| 42, then 43 | `RxError.moreThanOneElement` at 43 |
| 42, then silence | Still waiting |
| 42, dispose, then complete | No result for this subscriber |

Taking only the first element before conversion hides a broken upstream promise. It makes sense if the question really is “What was the first update?”

## Why did retry stop working?

An error ends the subscription that receives it. If one failed fetch reaches the outer tap subscription, future taps have no listener. Handle a recoverable request error inside the switch so the next tap can start again.

```swift
import RxSwift

enum FetchError: Error { case offline }
let taps = PublishSubject<Void>()
var attempts = 0
var states: [String] = []
let binding = taps.flatMapLatest { _ in
    Observable<String>.deferred {
        attempts += 1
        return attempts < 3 ? .error(FetchError.offline) : .just("Ready")
    }
    .retry(2)
    .catchAndReturn("Try again")
}.subscribe(onNext: { states.append($0) })

taps.onNext(())
assert(attempts == 2 && states == ["Try again"])
taps.onNext(())
assert(attempts == 3 && states == ["Try again", "Ready"])
binding.dispose()
```

**Why two attempts instead of three on the first tap?** The count includes the original subscription. Deferred creation starts fresh work each time. Resubscribing to an already failed subject just gives you the same failure. In production, classify failures and space out retries. Repeating an invalid request immediately only spends resources.

## Who owns the binding?

**How does this reach UIKit?** RxCocoa connects controls to sequences. Read `searchBar.rx.text.orEmpty`, produce a stream of display strings, and bind it to `label.rx.text`. A Driver suits UI state when you provide a recovery path for errors. A Signal suits transient events that should skip replay. A disconnected listener can miss a Signal entirely.

**Which scheduler moves the work?** A scheduler decides where and when scheduled work runs. Use `subscribe(on:)` to schedule subscription and unsubscription. Use `observe(on:)` before expensive decoding to move downstream processing to a worker, then again before touching UIKit to deliver on the main scheduler. Scheduling the subscription cannot move decoding you already performed when constructing the feed.

**Why is the old cell still updating?** A DisposeBag disposes its contents when the bag deallocates. A controller's bag can outlive every configuration of a reused cell. Give the cell a bag and replace it on each configuration. Check identity at the final assignment if a separate callback can still arrive.

**Why did the controller never deallocate?** Trace controller → bag → subscription → closure → controller. A weak capture can break that cycle. An individual disposable lets you end one subscription early. Cleanup must be implemented by the source, and a callback already running can still finish.

**Senior follow-up** — Two screens subscribe to the same cold fetch. Count the underlying requests, then share one connection and repeat with overlapping subscriptions. Now disconnect both and subscribe again. Explain why sharing while connected does not give you a persistent offline cache.

## Check your reasoning

Consult the [observable contract](https://docs.rxswift.org/protocols/observabletype), [traits guide](https://github.com/ReactiveX/RxSwift/blob/6.10.2/Documentation/Traits.md) and [asSingle implementation](https://github.com/ReactiveX/RxSwift/blob/6.10.2/RxSwift/Observables/AsSingle.swift). Then try the [order tracking interview](order-tracking-interview.md).

---

**Check yourself** — Why does asSingle wait after one value? What changes if another value arrives before completion?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Platform features](features.md) · [Next · Testing](testing.md)
