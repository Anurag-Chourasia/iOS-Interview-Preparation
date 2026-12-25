# Interview question index

**[Practice 819 individual iOS questions and 41 coding exercises](https://anurag-chourasia.github.io/iOS-Interview-Preparation/questions.html)**

Search by API or question number, answer aloud and mark each one **Done** or **Review later**. Open **Go deeper** for a related worked example or follow-up. Each iOS question has its own follow-up. Related questions share case studies. [Modern Swift](https://anurag-chourasia.github.io/iOS-Interview-Preparation/questions.html#t28) covers Q800–Q819. [Learn the coding patterns](https://anurag-chourasia.github.io/iOS-Interview-Preparation/workshop.html#patterns) before attempting the exercises.

The chapter prompts below are another way into the same material. They overlap with the numbered questions.

Use **⌘F** on Mac, **Ctrl+F** on Windows or **Find in Page** on mobile. Search by concept, API name or coding problem. Each link opens the section containing the prompt. Predict the answer before reading it.

[Roadmap](ROADMAP.md) · [Coding problems](guides/coding.md) · [Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Home](README.md)

**Quick lookups** — [ARC](guides/memory.md#draw-the-owners) · [Actor reentrancy](guides/concurrency.md#protect-a-decision) · [Core Data](guides/persistence.md#understand-the-stack) · [Two Sum](guides/arrays.md#two-receipts-add-to-a-refund) · [SOLID](guides/architecture.md#make-solid-observable) · [Cell reuse](guides/uikit.md#reuse-the-view-without-reusing-the-answer)

**Language** — [Swift fundamentals](#swift-fundamentals) · [Memory management](#memory-management) · [Concurrency](#concurrency) · [Objective-C runtime](#objective-c-runtime)

**Coding** — [Coding practice](#coding-practice) · [Arrays and search](#arrays-and-search) · [Strings and stacks](#strings-and-stacks) · [Lists, trees and graphs](#lists-trees-and-graphs) · [Dynamic programming and windows](#dynamic-programming-and-windows)

**Interface** — [Human Interface Guidelines](#human-interface-guidelines) · [UIKit](#uikit) · [SwiftUI](#swiftui) · [Accessibility](#accessibility) · [Localization](#localization)

**App development** — [Architecture and SOLID](#architecture-and-solid) · [Networking](#networking) · [Persistence](#persistence) · [Notifications](#notifications) · [Platform features](#platform-features) · [RxSwift](#rxswift)

**Shipping** — [Testing](#testing) · [Debugging](#debugging) · [Performance](#performance) · [Security](#security) · [Code quality](#code-quality) · [CI and delivery](#ci-and-delivery) · [App Store distribution](#app-store-distribution)

**Design and interviews** — [System design](#system-design) · [Fintech](#fintech) · [Large-scale systems](#large-scale-systems) · [Behavioral interview](#behavioral-interview) · [Mock interview](#mock-interview)

## Swift fundamentals

[Open chapter](guides/swift.md) · value semantics, copy-on-write, optionals, weak references, generics, type erasure, throws, rethrows, property wrappers

**[Does a copy freeze everything?](guides/swift.md#does-a-copy-freeze-everything)**

- [If I use a struct and declare it with `let`, how can the saved order change?](guides/swift.md#does-a-copy-freeze-everything)
- [Which line would the compiler reject?](guides/swift.md#does-a-copy-freeze-everything)
- [Was the array copied at assignment?](guides/swift.md#does-a-copy-freeze-everything)
- [How would you fix the receipt?](guides/swift.md#does-a-copy-freeze-everything)

**[What does missing mean?](guides/swift.md#what-does-missing-mean)**

- [Is a missing delivery fee the same as free delivery?](guides/swift.md#what-does-missing-mean)
- [When does an optional stop being enough?](guides/swift.md#what-does-missing-mean)

**[Who keeps the screen alive?](guides/swift.md#who-keeps-the-screen-alive)**

- [Why does a dismissed checkout still receive callbacks?](guides/swift.md#who-keeps-the-screen-alive)
- [What happens if you remove the capture list and use `self.count += 1`?](guides/swift.md#who-keeps-the-screen-alive)
- [Is every closure escaping?](guides/swift.md#who-keeps-the-screen-alive)
- [Should I capture weakly everywhere?](guides/swift.md#who-keeps-the-screen-alive)

**[Which implementation runs?](guides/swift.md#which-implementation-runs)**

- [A formatter works in isolation. Why does a generic caller print a different label?](guides/swift.md#which-implementation-runs)
- [How do you repair it?](guides/swift.md#which-implementation-runs)
- [When do I need a base class?](guides/swift.md#which-implementation-runs)
- [What about `static` and `class`?](guides/swift.md#which-implementation-runs)

**[Which type information matters?](guides/swift.md#which-type-information-matters)**

- [Why keep an associated type?](guides/swift.md#which-type-information-matters)
- [How do I put different ticket types into a single list?](guides/swift.md#which-type-information-matters)
- [What did we lose?](guides/swift.md#which-type-information-matters)
- [Can the compiler stop me passing a driver ID as an order ID?](guides/swift.md#which-type-information-matters)

**[How should failures travel?](guides/swift.md#how-should-failures-travel)**

- [When would you choose throws, rethrows or Result?](guides/swift.md#how-should-failures-travel)
- [Why does cleanup happen first?](guides/swift.md#how-should-failures-travel)

**[When does a property change?](guides/swift.md#when-does-a-property-change)**

- [A subtotal stays at yesterday's price. What would you inspect?](guides/swift.md#when-does-a-property-change)
- [Why two edits?](guides/swift.md#when-does-a-property-change)
- [Can two threads safely initialize the same lazy instance property?](guides/swift.md#when-does-a-property-change)

**[What should a module expose?](guides/swift.md#what-should-a-module-expose)**

- [A partner can call my API but cannot subclass the type. Why?](guides/swift.md#what-should-a-module-expose)
- [Would one shared formatter solve inconsistent output?](guides/swift.md#what-should-a-module-expose)
- [When would you invent an operator?](guides/swift.md#what-should-a-module-expose)

[Back to topics](#interview-question-index)

## Memory management

[Open chapter](guides/memory.md) · ARC, automatic reference counting, retain cycles, deinit, autorelease pools, Instruments, NSCache

**[Draw the owners](guides/memory.md#draw-the-owners)**

- [What does ARC count?](guides/memory.md#draw-the-owners)
- [Why did my controller survive a pop?](guides/memory.md#draw-the-owners)
- [Should I cancel everything in deinit?](guides/memory.md#draw-the-owners)

**[Separate a leak from a peak](guides/memory.md#separate-a-leak-from-a-peak)**

- [What would you actually do in Xcode?](guides/memory.md#separate-a-leak-from-a-peak)
- [Why can a function returning leave memory behind?](guides/memory.md#separate-a-leak-from-a-peak)
- [When does an autorelease pool help?](guides/memory.md#separate-a-leak-from-a-peak)

**[Budget the pixels](guides/memory.md#budget-the-pixels)**

- [Why does a small download consume so much memory?](guides/memory.md#budget-the-pixels)
- [How do I load a thumbnail without decoding the full original first?](guides/memory.md#budget-the-pixels)
- [What breaks for aspect fill?](guides/memory.md#budget-the-pixels)
- [How should the list own images?](guides/memory.md#budget-the-pixels)

**[Decide what can disappear](guides/memory.md#decide-what-can-disappear)**

- [Why use NSCache instead of a dictionary?](guides/memory.md#decide-what-can-disappear)
- [How do you prevent a rush of duplicate requests?](guides/memory.md#decide-what-can-disappear)
- [What do you discard during a memory warning?](guides/memory.md#decide-what-can-disappear)

**[Keep a database page small](guides/memory.md#keep-a-database-page-small)**

- [How can 100 fetched rows trigger hundreds of queries?](guides/memory.md#keep-a-database-page-small)
- [Would you eagerly load everything?](guides/memory.md#keep-a-database-page-small)
- [Why do imported objects survive after a batch ends?](guides/memory.md#keep-a-database-page-small)

**[Follow the slow frame](guides/memory.md#follow-the-slow-frame)**

- [What if memory is stable but scrolling still stutters?](guides/memory.md#follow-the-slow-frame)
- [Does an async function fix it?](guides/memory.md#follow-the-slow-frame)
- [What should happen at launch?](guides/memory.md#follow-the-slow-frame)
- [How would you reduce binary size?](guides/memory.md#follow-the-slow-frame)

[Back to topics](#interview-question-index)

## Concurrency

[Open chapter](guides/concurrency.md) · actor reentrancy, async/await, MainActor, GCD, TaskGroup, cancellation, continuations

**[Protect a decision](guides/concurrency.md#protect-a-decision)**

- [What does actor isolation buy me?](guides/concurrency.md#protect-a-decision)
- [Where could this still break?](guides/concurrency.md#protect-a-decision)
- [Is a lock equivalent?](guides/concurrency.md#protect-a-decision)

**[Know what waits](guides/concurrency.md#know-what-waits)**

- [What is Grand Central Dispatch?](guides/concurrency.md#know-what-waits)
- [Why did updating from the main queue freeze the app?](guides/concurrency.md#know-what-waits)
- [Which quality of service should I use?](guides/concurrency.md#know-what-waits)
- [Can I wait for two existing callback APIs?](guides/concurrency.md#know-what-waits)
- [Can I use a semaphore to cap downloads?](guides/concurrency.md#know-what-waits)

**[Model dependencies](guides/concurrency.md#model-dependencies)**

- [Why use OperationQueue when Dispatch already schedules work?](guides/concurrency.md#model-dependencies)
- [What happens if I cancel during execution?](guides/concurrency.md#model-dependencies)

**[Limit the number of children](guides/concurrency.md#limit-the-number-of-children)**

- [Does async mean parallel?](guides/concurrency.md#limit-the-number-of-children)
- [How do you start at most two jobs while keeping input order?](guides/concurrency.md#limit-the-number-of-children)
- [How do errors leave the group?](guides/concurrency.md#limit-the-number-of-children)

**[Give UI work an owner](guides/concurrency.md#give-ui-work-an-owner)**

- [What belongs on MainActor?](guides/concurrency.md#give-ui-work-an-owner)
- [If both updates ran on MainActor, why bother with the token?](guides/concurrency.md#give-ui-work-an-owner)
- [Does Task move expensive work off the UI?](guides/concurrency.md#give-ui-work-an-owner)

**[Bridge one answer or many](guides/concurrency.md#bridge-one-answer-or-many)**

- [How do I adapt a legacy lookup?](guides/concurrency.md#bridge-one-answer-or-many)
- [What if cancellation and completion race?](guides/concurrency.md#bridge-one-answer-or-many)
- [What if a location feed calls back repeatedly?](guides/concurrency.md#bridge-one-answer-or-many)

[Back to topics](#interview-question-index)

## Objective-C runtime

[Open chapter](guides/runtime.md) · KVO, KVC, selectors, IMP, swizzling, associated objects, bridging

**[Trace the message](guides/runtime.md#trace-the-message)**

- [What does the runtime do?](guides/runtime.md#trace-the-message)
- [Which pieces are involved?](guides/runtime.md#trace-the-message)
- [Why two lookup functions?](guides/runtime.md#trace-the-message)
- [Can I just perform a selector?](guides/runtime.md#trace-the-message)

**[Observe the write](guides/runtime.md#observe-the-write)**

- [KVC or KVO?](guides/runtime.md#observe-the-write)
- [What would you inspect first?](guides/runtime.md#observe-the-write)

**[Add behavior carefully](guides/runtime.md#add-behavior-carefully)**

- [How does dynamic resolution work?](guides/runtime.md#add-behavior-carefully)
- [Why avoid exchanging implementations?](guides/runtime.md#add-behavior-carefully)
- [Can a category add storage?](guides/runtime.md#add-behavior-carefully)
- [What about associated objects?](guides/runtime.md#add-behavior-carefully)

**[Explain the lifetime](guides/runtime.md#explain-the-lifetime)**

- [Who releases an Objective-C object?](guides/runtime.md#explain-the-lifetime)
- [Why copy a string?](guides/runtime.md#explain-the-lifetime)
- [Does atomic make the model safe?](guides/runtime.md#explain-the-lifetime)

**[Cross the language boundary](guides/runtime.md#cross-the-language-boundary)**

- [Which header goes where?](guides/runtime.md#cross-the-language-boundary)
- [Why is my Swift method missing?](guides/runtime.md#cross-the-language-boundary)

[Back to topics](#interview-question-index)

## Coding practice

[Open chapter](guides/coding.md) · DSA, complexity, algorithms, data structures

[All 41 problems by name and pattern](guides/coding.md)

[Back to topics](#interview-question-index)

## Arrays and search

[Open chapter](guides/arrays.md) · hash maps, binary search, two pointers, Kadane

**[Two Sum](guides/arrays.md#two-receipts-add-to-a-refund)**

- [Find two distinct positions whose values add to the target.](guides/arrays.md#two-receipts-add-to-a-refund)
- [Why check first?](guides/arrays.md#two-receipts-add-to-a-refund)

**[Contains Duplicate](guides/arrays.md#duplicate-scans)**

- [Can you stop at the first repeated ID?](guides/arrays.md#duplicate-scans)
- [Which duplicate wins?](guides/arrays.md#duplicate-scans)

**[Best Time to Buy and Sell Stock](guides/arrays.md#buy-before-selling)**

- [What is the largest gain from at most one purchase and one later sale?](guides/arrays.md#buy-before-selling)
- [Why can't I subtract the global minimum from the maximum?](guides/arrays.md#buy-before-selling)

**[Product of Array Except Self](guides/arrays.md#products-with-one-item-missing)**

- [Give each station the product of all other readings without division.](guides/arrays.md#products-with-one-item-missing)
- [Why 1 for one station?](guides/arrays.md#products-with-one-item-missing)

**[Maximum Subarray (Kadane)](guides/arrays.md#best-uninterrupted-stretch)**

- [Which nonempty consecutive run has the highest total?](guides/arrays.md#best-uninterrupted-stretch)
- [Why initialize from the first value?](guides/arrays.md#best-uninterrupted-stretch)

**[3Sum](guides/arrays.md#three-entries-balance)**

- [Return unique value triples totaling zero.](guides/arrays.md#three-entries-balance)
- [Why skip equal left values after a match?](guides/arrays.md#three-entries-balance)

**[Container With Most Water](guides/arrays.md#two-walls-form-a-tank)**

- [Choose two vertical walls for the largest rectangular capacity.](guides/arrays.md#two-walls-form-a-tank)
- [Why discard the lower wall?](guides/arrays.md#two-walls-form-a-tank)

**[Trapping Rain Water](guides/arrays.md#rain-above-a-skyline)**

- [How much water stays above all bars after rain?](guides/arrays.md#rain-above-a-skyline)
- [Could the previous tank formula work here?](guides/arrays.md#rain-above-a-skyline)

**[Merge Intervals](guides/arrays.md#merge-booking-intervals)**

- [Combine overlapping closed intervals, including shared endpoints.](guides/arrays.md#merge-booking-intervals)
- [What breaks with real room bookings?](guides/arrays.md#merge-booking-intervals)

**[Rotate Array](guides/arrays.md#rotate-a-duty-roster)**

- [Move everyone right by k positions, in place.](guides/arrays.md#rotate-a-duty-roster)
- [Does in-place guarantee no allocation?](guides/arrays.md#rotate-a-duty-roster)

**[Binary Search](guides/arrays.md#find-the-earliest-match)**

- [Find the first price equal to a target in sorted data.](guides/arrays.md#find-the-earliest-match)
- [Why keep searching after equality?](guides/arrays.md#find-the-earliest-match)

[Back to topics](#interview-question-index)

## Strings and stacks

[Open chapter](guides/strings.md) · Unicode, anagrams, sliding window, minimum stack, RPN

**[Reverse String](guides/strings.md#reverse-a-display-name)**

- [What should stay intact?](guides/strings.md#reverse-a-display-name)
- [Will reversing twice always restore the input?](guides/strings.md#reverse-a-display-name)

**[Valid Palindrome](guides/strings.md#read-a-badge-both-ways)**

- [Should punctuation and case matter?](guides/strings.md#read-a-badge-both-ways)
- [What about a string of punctuation?](guides/strings.md#read-a-badge-both-ways)

**[Valid Anagram](guides/strings.md#same-tiles-in-another-order)**

- [Do two names contain the same characters with the same counts?](guides/strings.md#same-tiles-in-another-order)
- [Why does a set fail?](guides/strings.md#same-tiles-in-another-order)

**[Group Anagrams](guides/strings.md#group-rearranged-names)**

- [How would you find every anagram family without comparing every pair?](guides/strings.md#group-rearranged-names)
- [Why keep a character array as the key?](guides/strings.md#group-rearranged-names)

**[Longest Substring Without Repeating Characters](guides/strings.md#longest-stretch-without-repetition)**

- [How far left can a window extend?](guides/strings.md#longest-stretch-without-repetition)
- [Why take the maximum?](guides/strings.md#longest-stretch-without-repetition)

**[Minimum Window Substring](guides/strings.md#shortest-stretch-containing-a-request)**

- [Find the shortest substring covering all requested tiles, repeats included.](guides/strings.md#shortest-stretch-containing-a-request)
- [Why is the nested loop linear?](guides/strings.md#shortest-stretch-containing-a-request)

**[Valid Parentheses](guides/strings.md#close-brackets-in-order)**

- [Can counting opening and closing brackets prove validity?](guides/strings.md#close-brackets-in-order)
- [Where does the count approach fail?](guides/strings.md#close-brackets-in-order)

**[Min Stack](guides/strings.md#a-minimum-that-survives-undo)**

- [How can pop restore the previous minimum in constant time?](guides/strings.md#a-minimum-that-survives-undo)
- [What breaks with a single minimum variable?](guides/strings.md#a-minimum-that-survives-undo)

**[Evaluate Reverse Polish Notation](guides/strings.md#evaluate-a-postfix-receipt)**

- [Read numbers and binary operators in reverse Polish notation.](guides/strings.md#evaluate-a-postfix-receipt)
- [Why test subtraction?](guides/strings.md#evaluate-a-postfix-receipt)

[Back to topics](#interview-question-index)

## Lists, trees and graphs

[Open chapter](guides/traversal.md) · linked lists, DFS, BFS, cycle detection, graph cloning, topological sort

**[Reverse Linked List](guides/traversal.md#reverse-a-chain)**

- [Can you reverse a singly linked list without an extra list?](guides/traversal.md#reverse-a-chain)
- [Who else sees the change?](guides/traversal.md#reverse-a-chain)

**[Linked List Cycle](guides/traversal.md#detect-a-repeated-node)**

- [Can two stops with the same name prove a route loops?](guides/traversal.md#detect-a-repeated-node)
- [What if stamps cost too much memory?](guides/traversal.md#detect-a-repeated-node)

**[Linked List Cycle II](guides/traversal.md#find-a-loop-and-its-entrance)**

- [Can you find the first node on a loop without storing the route?](guides/traversal.md#find-a-loop-and-its-entrance)
- [Why restart one walker at the head?](guides/traversal.md#find-a-loop-and-its-entrance)
- [Why disconnect the last link?](guides/traversal.md#find-a-loop-and-its-entrance)

**[Merge Two Sorted Lists](guides/traversal.md#merge-two-sorted-queues)**

- [Two queues are sorted by arrival minute. Can you serve everyone in order?](guides/traversal.md#merge-two-sorted-queues)
- [What if the lists share a tail?](guides/traversal.md#merge-two-sorted-queues)

**[Maximum Depth of Binary Tree](guides/traversal.md#measure-tree-depth)**

- [How many nodes are on the longest path from the root to a leaf?](guides/traversal.md#measure-tree-depth)
- [Where does recursion break?](guides/traversal.md#measure-tree-depth)

**[Binary Tree Inorder Traversal](guides/traversal.md#read-a-tree-in-order)**

- [How can you visit left, node, right without recursion?](guides/traversal.md#read-a-tree-in-order)
- [Should the numbers be sorted?](guides/traversal.md#read-a-tree-in-order)

**[Binary Tree Level Order Traversal](guides/traversal.md#read-a-tree-by-level)**

- [How do you keep children out of the current row?](guides/traversal.md#read-a-tree-by-level)
- [Why avoid repeatedly removing the first element of an Array?](guides/traversal.md#read-a-tree-by-level)

**[Number of Islands](guides/traversal.md#count-islands)**

- [How many connected land masses appear on a grid?](guides/traversal.md#count-islands)
- [What changed when diagonal roads were built?](guides/traversal.md#count-islands)

**[Clone Graph](guides/traversal.md#clone-a-graph)**

- [Can copying a station twice break the route?](guides/traversal.md#clone-a-graph)
- [What would you change for a real map?](guides/traversal.md#clone-a-graph)

**[Course Schedule](guides/traversal.md#schedule-prerequisites)**

- [Can every course finish?](guides/traversal.md#schedule-prerequisites)
- [Must the ready list be FIFO?](guides/traversal.md#schedule-prerequisites)

[Back to topics](#interview-question-index)

## Dynamic programming and windows

[Open chapter](guides/state.md) · backtracking, sliding window maximum, LIS, edit distance, permutations, subsets

**[Climbing Stairs](guides/state.md#count-ways-up-a-staircase)**

- [You may climb one or two steps at a time. How many routes reach step n?](guides/state.md#count-ways-up-a-staircase)
- [How can zero steps have a route?](guides/state.md#count-ways-up-a-staircase)

**[House Robber](guides/state.md#choose-nonadjacent-appointments)**

- [Maximize fees when consecutive appointments conflict.](guides/state.md#choose-nonadjacent-appointments)
- [Why skip the biggest appointment?](guides/state.md#choose-nonadjacent-appointments)

**[Coin Change](guides/state.md#pay-with-the-fewest-coins)**

- [Can you always take the largest coin first?](guides/state.md#pay-with-the-fewest-coins)
- [What if each coin can be used once?](guides/state.md#pay-with-the-fewest-coins)

**[Sliding Window Maximum](guides/state.md#largest-value-in-the-last-k-readings)**

- [How can we discard a reading before it expires?](guides/state.md#largest-value-in-the-last-k-readings)
- [Why indices instead of values?](guides/state.md#largest-value-in-the-last-k-readings)

**[Moving Average from Data Stream](guides/state.md#moving-average-of-a-live-feed)**

- [Do we also discard smaller readings for an average?](guides/state.md#moving-average-of-a-live-feed)
- [Why divide the first sample by one?](guides/state.md#moving-average-of-a-live-feed)

**[Top K Frequent Elements](guides/state.md#most-frequent-error-codes)**

- [Which k codes occur most often?](guides/state.md#most-frequent-error-codes)
- [What if k is tiny?](guides/state.md#most-frequent-error-codes)

**[Permutations](guides/state.md#arrange-every-stop)**

- [List every distinct route through the supplied stops.](guides/state.md#arrange-every-stop)
- [Why a set per depth?](guides/state.md#arrange-every-stop)

**[Subsets](guides/state.md#pick-any-subset)**

- [Which optional toppings can we choose?](guides/state.md#pick-any-subset)
- [Why is the empty selection present?](guides/state.md#pick-any-subset)

**[Longest Increasing Subsequence](guides/state.md#longest-increasing-subsequence)**

- [How many readings can you retain in strictly increasing order while skipping noise?](guides/state.md#longest-increasing-subsequence)
- [Can I return tails as the sequence?](guides/state.md#longest-increasing-subsequence)

**[Edit Distance](guides/state.md#edit-distance-between-labels)**

- [How many single-character insertions, deletions and substitutions convert one label into another?](guides/state.md#edit-distance-between-labels)
- [Why does swapping two letters cost two?](guides/state.md#edit-distance-between-labels)

**[Single Number II](guides/state.md#one-signal-among-triples)**

- [Every integer occurs three times except one that occurs once. Can we recover it without a dictionary?](guides/state.md#one-signal-among-triples)
- [Why doesn't XOR work?](guides/state.md#one-signal-among-triples)

[Back to topics](#interview-question-index)

## Human Interface Guidelines

[Open chapter](guides/interface.md) · HIG, navigation, popovers, alerts, haptics, SF Symbols, Dark Mode

**[Choose a destination](guides/interface.md#choose-a-destination)**

- [Tabs or a navigation bar?](guides/interface.md#choose-a-destination)
- [How does the design adapt?](guides/interface.md#choose-a-destination)

**[Decide whether to interrupt](guides/interface.md#decide-whether-to-interrupt)**

- [Should editing the pickup time push a new screen?](guides/interface.md#decide-whether-to-interrupt)
- [Action sheet or alert?](guides/interface.md#decide-whether-to-interrupt)
- [How many buttons?](guides/interface.md#decide-whether-to-interrupt)

**[Pick the control by the decision](guides/interface.md#pick-the-control-by-the-decision)**

- [Is a 20-point icon too small?](guides/interface.md#pick-the-control-by-the-decision)
- [What belongs on the primary button?](guides/interface.md#pick-the-control-by-the-decision)

**[Provide feedback without hiding actions](guides/interface.md#provide-feedback-without-hiding-actions)**

- [What should the phone feel like?](guides/interface.md#provide-feedback-without-hiding-actions)
- [Is Haptic Touch just renamed 3D Touch?](guides/interface.md#provide-feedback-without-hiding-actions)

**[Read it at dusk](guides/interface.md#read-it-at-dusk)**

- [Why did the border disappear in Dark Mode?](guides/interface.md#read-it-at-dusk)
- [What is the system font?](guides/interface.md#read-it-at-dusk)
- [How do SF Symbols help?](guides/interface.md#read-it-at-dusk)

[Back to topics](#interview-question-index)

## UIKit

[Open chapter](guides/uikit.md) · viewDidLoad, Auto Layout, constraints, UITableView, cell reuse, hit testing, Core Animation

**[Pick the right lifecycle callback](guides/uikit.md#pick-the-right-lifecycle-callback)**

- [Why did the receipt keep showing yesterday's address?](guides/uikit.md#pick-the-right-lifecycle-callback)
- [Which one runs once?](guides/uikit.md#pick-the-right-lifecycle-callback)
- [How do I choose a XIB, a storyboard or code?](guides/uikit.md#pick-the-right-lifecycle-callback)

**[Give the price room](guides/uikit.md#give-the-price-room)**

- [Why did the title push the price offscreen?](guides/uikit.md#give-the-price-room)
- [What does this example leave out?](guides/uikit.md#give-the-price-room)
- [What if both labels matter?](guides/uikit.md#give-the-price-room)

**[Trace the touch](guides/uikit.md#trace-the-touch)**

- [Why does part of a visible button ignore taps?](guides/uikit.md#trace-the-touch)
- [Do all ancestors receive the same tap?](guides/uikit.md#trace-the-touch)
- [Why not add a tap recognizer everywhere?](guides/uikit.md#trace-the-touch)

**[Reuse the view without reusing the answer](guides/uikit.md#reuse-the-view-without-reusing-the-answer)**

- [Why did a stale picture survive cancellation?](guides/uikit.md#reuse-the-view-without-reusing-the-answer)
- [Why increment in configure too?](guides/uikit.md#reuse-the-view-without-reusing-the-answer)
- [Which list would you choose?](guides/uikit.md#reuse-the-view-without-reusing-the-answer)
- [How do I keep scrolling smooth?](guides/uikit.md#reuse-the-view-without-reusing-the-answer)

**[Coordinate refresh and navigation](guides/uikit.md#coordinate-refresh-and-navigation)**

- [Who decides what a tap does?](guides/uikit.md#coordinate-refresh-and-navigation)
- [Where does pull-to-refresh end?](guides/uikit.md#coordinate-refresh-and-navigation)

**[Animate the right state](guides/uikit.md#animate-the-right-state)**

- [What is Core Animation doing for a UIView?](guides/uikit.md#animate-the-right-state)
- [Why does the layer snap back?](guides/uikit.md#animate-the-right-state)
- [How do you build a custom presentation?](guides/uikit.md#animate-the-right-state)

[Back to topics](#interview-question-index)

## SwiftUI

[Open chapter](guides/swiftui.md) · State, StateObject, ObservedObject, Binding, Environment, Observation, view identity, NavigationStack, ViewBuilder

**[A description with an identity](guides/swiftui.md#a-description-with-an-identity)**

- [Why can a new view value keep old state?](guides/swiftui.md#a-description-with-an-identity)
- [What is a View?](guides/swiftui.md#a-description-with-an-identity)
- [Why a builder instead of AnyView?](guides/swiftui.md#a-description-with-an-identity)
- [Which part owns identity?](guides/swiftui.md#a-description-with-an-identity)
- [What resets state deliberately?](guides/swiftui.md#a-description-with-an-identity)

**[Find the source of truth](guides/swiftui.md#find-the-source-of-truth)**

- [Who owns an edit?](guides/swiftui.md#find-the-source-of-truth)
- [What if Cancel must discard edits?](guides/swiftui.md#find-the-source-of-truth)
- [When do StateObject and ObservedObject differ?](guides/swiftui.md#find-the-source-of-truth)
- [Does Combine redraw everything?](guides/swiftui.md#find-the-source-of-truth)
- [What changes with Observation?](guides/swiftui.md#find-the-source-of-truth)
- [What goes in the environment?](guides/swiftui.md#find-the-source-of-truth)

**[Make the layout explain itself](guides/swiftui.md#make-the-layout-explain-itself)**

- [How does a view decide its size?](guides/swiftui.md#make-the-layout-explain-itself)
- [Which stack?](guides/swiftui.md#make-the-layout-explain-itself)
- [Why does moving padding change the yellow area?](guides/swiftui.md#make-the-layout-explain-itself)
- [When does GeometryReader cause trouble?](guides/swiftui.md#make-the-layout-explain-itself)
- [When should I implement Layout?](guides/swiftui.md#make-the-layout-explain-itself)
- [How do I keep checkout above the home indicator?](guides/swiftui.md#make-the-layout-explain-itself)

**[Navigate with data](guides/swiftui.md#navigate-with-data)**

- [Why did tapping a notification push two screens?](guides/swiftui.md#navigate-with-data)
- [Where does this demo stop?](guides/swiftui.md#navigate-with-data)
- [Why migrate from NavigationView?](guides/swiftui.md#navigate-with-data)
- [Which presentation is appropriate?](guides/swiftui.md#navigate-with-data)

**[Animate change without losing meaning](guides/swiftui.md#animate-change-without-losing-meaning)**

- [Why did unrelated labels slide around?](guides/swiftui.md#animate-change-without-losing-meaning)
- [Why Button over onTapGesture?](guides/swiftui.md#animate-change-without-losing-meaning)
- [How would you draw a progress mark?](guides/swiftui.md#animate-change-without-losing-meaning)

**[Explain a flickering list](guides/swiftui.md#explain-a-flickering-list)**

- [List or ForEach?](guides/swiftui.md#explain-a-flickering-list)
- [What if every scroll starts a request?](guides/swiftui.md#explain-a-flickering-list)
- [What if the work must survive navigation?](guides/swiftui.md#explain-a-flickering-list)
- [Why does body run so often?](guides/swiftui.md#explain-a-flickering-list)
- [What can leak in a value-based view?](guides/swiftui.md#explain-a-flickering-list)

**[Cross the UIKit boundary](guides/swiftui.md#cross-the-uikit-boundary)**

- [Should a UIKit app be rewritten to use SwiftUI?](guides/swiftui.md#cross-the-uikit-boundary)
- [Where can this bridge break?](guides/swiftui.md#cross-the-uikit-boundary)
- [Is MVVM required?](guides/swiftui.md#cross-the-uikit-boundary)
- [How would you prove the cart fix?](guides/swiftui.md#cross-the-uikit-boundary)

[Back to topics](#interview-question-index)

## Accessibility

[Open chapter](guides/accessibility.md) · VoiceOver, Dynamic Type, traits, Switch Control, WCAG, Reduce Motion

**[Name the action and its state](guides/accessibility.md#name-the-action-and-its-state)**

- [What does VoiceOver need?](guides/accessibility.md#name-the-action-and-its-state)
- [Does passing this assertion guarantee correct speech?](guides/accessibility.md#name-the-action-and-its-state)
- [Which images should be focusable?](guides/accessibility.md#name-the-action-and-its-state)

**[Choose the stops and their order](guides/accessibility.md#choose-the-stops-and-their-order)**

- [What is an accessibility element?](guides/accessibility.md#choose-the-stops-and-their-order)
- [Why override the order?](guides/accessibility.md#choose-the-stops-and-their-order)
- [How do reusable cells break this?](guides/accessibility.md#choose-the-stops-and-their-order)
- [How would you expose a custom stepper?](guides/accessibility.md#choose-the-stops-and-their-order)

**[Let content grow](guides/accessibility.md#let-content-grow)**

- [What is Dynamic Type?](guides/accessibility.md#let-content-grow)
- [What about a custom font?](guides/accessibility.md#let-content-grow)
- [How would you support SwiftUI?](guides/accessibility.md#let-content-grow)

**[Preserve meaning during change](guides/accessibility.md#preserve-meaning-during-change)**

- [When should the phone speak without a swipe?](guides/accessibility.md#preserve-meaning-during-change)
- [What if a selected item disappears?](guides/accessibility.md#preserve-meaning-during-change)
- [How do motion and transparency preferences affect design?](guides/accessibility.md#preserve-meaning-during-change)
- [How much contrast is enough?](guides/accessibility.md#preserve-meaning-during-change)

**[Test a complete purchase](guides/accessibility.md#test-a-complete-purchase)**

- [Can Accessibility Inspector certify the flow?](guides/accessibility.md#test-a-complete-purchase)
- [What does a useful bug report contain?](guides/accessibility.md#test-a-complete-purchase)

[Back to topics](#interview-question-index)

## Localization

[Open chapter](guides/localization.md) · internationalization, string catalogs, RTL, plurals, Locale, DateFormatter, XLIFF

**[Separate decisions before formatting](guides/localization.md#separate-decisions-before-formatting)**

- [What is internationalization?](guides/localization.md#separate-decisions-before-formatting)
- [What does a locale identifier encode?](guides/localization.md#separate-decisions-before-formatting)

**[Give translators a complete thought](guides/localization.md#give-translators-a-complete-thought)**

- [Where do strings live?](guides/localization.md#give-translators-a-complete-thought)
- [What if the same word appears twice?](guides/localization.md#give-translators-a-complete-thought)
- [Why does count == 1 fail internationally?](guides/localization.md#give-translators-a-complete-thought)
- [How do I localize a storyboard?](guides/localization.md#give-translators-a-complete-thought)

**[Preserve the amount](guides/localization.md#preserve-the-amount)**

- [Why use NumberFormatter or a format style?](guides/localization.md#preserve-the-amount)
- [Could you reuse the division by 100 for every currency?](guides/localization.md#preserve-the-amount)

**[Preserve the appointment](guides/localization.md#preserve-the-appointment)**

- [Should I persist “10:30 AM”?](guides/localization.md#preserve-the-appointment)
- [What breaks at daylight saving boundaries?](guides/localization.md#preserve-the-appointment)

**[Read the layout in both directions](guides/localization.md#read-the-layout-in-both-directions)**

- [Should every icon flip in Arabic?](guides/localization.md#read-the-layout-in-both-directions)
- [How do I test before translations arrive?](guides/localization.md#read-the-layout-in-both-directions)
- [Can a setting switch languages at runtime?](guides/localization.md#read-the-layout-in-both-directions)

**[Ship the translations](guides/localization.md#ship-the-translations)**

- [How do translators receive changes?](guides/localization.md#ship-the-translations)
- [Why is the store listing still English?](guides/localization.md#ship-the-translations)

[Back to topics](#interview-question-index)

## Architecture and SOLID

[Open chapter](guides/architecture.md) · MVC, MVVM, VIPER, Clean Architecture, dependency injection, Coordinator, repository, Combine

**[Trace a single tap](guides/architecture.md#trace-a-single-tap)**

- [Where does a cancellation rule live?](guides/architecture.md#trace-a-single-tap)
- [Can MVVM and Clean Architecture coexist?](guides/architecture.md#trace-a-single-tap)
- [How would you choose?](guides/architecture.md#trace-a-single-tap)

**[Make SOLID observable](guides/architecture.md#make-solid-observable)**

- [A formatter compiled, passed review and opened another customer's order. Which principle failed?](guides/architecture.md#make-solid-observable)
- [Can you make the bug impossible at this boundary?](guides/architecture.md#make-solid-observable)
- [Is dependency injection the same as dependency inversion?](guides/architecture.md#make-solid-observable)

**[Assemble the feature](guides/architecture.md#assemble-the-feature)**

- [Where should dependencies be created?](guides/architecture.md#assemble-the-feature)
- [How is a repository different from a network wrapper?](guides/architecture.md#assemble-the-feature)
- [Should every class have a protocol?](guides/architecture.md#assemble-the-feature)
- [Factory or builder?](guides/architecture.md#assemble-the-feature)
- [Why avoid a singleton for the current basket?](guides/architecture.md#assemble-the-feature)

**[Change one behavior](guides/architecture.md#change-one-behavior)**

- [Can a command always be undone?](guides/architecture.md#change-one-behavior)
- [What if the quantity went from 5 to 3 and back to 5?](guides/architecture.md#change-one-behavior)

**[Draw module boundaries](guides/architecture.md#draw-module-boundaries)**

- [Where should navigation live?](guides/architecture.md#draw-module-boundaries)
- [How do you split a large app?](guides/architecture.md#draw-module-boundaries)
- [What would justify another module?](guides/architecture.md#draw-module-boundaries)

**[Follow a Combine subscription](guides/architecture.md#follow-a-combine-subscription)**

- [How does an order change reach the label?](guides/architecture.md#follow-a-combine-subscription)
- [How do I add a network request?](guides/architecture.md#follow-a-combine-subscription)
- [Where should error recovery go?](guides/architecture.md#follow-a-combine-subscription)
- [Combine or RxSwift?](guides/architecture.md#follow-a-combine-subscription)

[Back to topics](#interview-question-index)

## Networking

[Open chapter](guides/networking.md) · URLSession, HTTP, REST, GraphQL, WebSocket, retry, idempotency, cache, pagination

**[Did the request succeed?](guides/networking.md#did-the-request-succeed)**

- [The data task finished without throwing. Can I show the order?](guides/networking.md#did-the-request-succeed)
- [Why check the status first?](guides/networking.md#did-the-request-succeed)
- [Would every endpoint use that guard?](guides/networking.md#did-the-request-succeed)
- [What if the server sends a new status?](guides/networking.md#did-the-request-succeed)

**[Who owns the request?](guides/networking.md#who-owns-the-request)**

- [What does URLSession actually do?](guides/networking.md#who-owns-the-request)
- [How would you make a multipart upload?](guides/networking.md#who-owns-the-request)
- [What if the app leaves the foreground?](guides/networking.md#who-owns-the-request)
- [Does async mean background?](guides/networking.md#who-owns-the-request)

**[Which response belongs on screen?](guides/networking.md#which-response-belongs-on-screen)**

- [I cancelled the old task. Why did stale data still win?](guides/networking.md#which-response-belongs-on-screen)
- [Where does this model break?](guides/networking.md#which-response-belongs-on-screen)
- [What belongs in URLCache?](guides/networking.md#which-response-belongs-on-screen)

**[When is retry dangerous?](guides/networking.md#when-is-retry-dangerous)**

- [A checkout timed out. Should I send it again?](guides/networking.md#when-is-retry-dangerous)
- [What about a read?](guides/networking.md#when-is-retry-dangerous)
- [How do you test the budget?](guides/networking.md#when-is-retry-dangerous)
- [Can reachability prevent errors?](guides/networking.md#when-is-retry-dangerous)

**[What crosses the trust boundary?](guides/networking.md#what-crosses-the-trust-boundary)**

- [Where should authentication live?](guides/networking.md#what-crosses-the-trust-boundary)
- [The server redirects an upload. Should the client follow?](guides/networking.md#what-crosses-the-trust-boundary)
- [Does HTTPS solve everything?](guides/networking.md#what-crosses-the-trust-boundary)
- [Would you pin a certificate?](guides/networking.md#what-crosses-the-trust-boundary)

**[How should the API evolve?](guides/networking.md#how-should-the-api-evolve)**

- [REST or GraphQL?](guides/networking.md#how-should-the-api-evolve)
- [Why did pagination skip an order?](guides/networking.md#how-should-the-api-evolve)
- [How live must tracking be?](guides/networking.md#how-should-the-api-evolve)

[Back to topics](#interview-question-index)

## Persistence

[Open chapter](guides/persistence.md) · Core Data, SQLite, NSManagedObjectContext, faulting, migration, CloudKit, UserDefaults, offline sync

**[Choose the smallest durable home](guides/persistence.md#choose-the-smallest-durable-home)**

- [Why avoid a giant defaults dictionary?](guides/persistence.md#choose-the-smallest-durable-home)
- [How do you save a small document?](guides/persistence.md#choose-the-smallest-durable-home)

**[Understand the stack](guides/persistence.md#understand-the-stack)**

- [Is Core Data just SQLite with Swift names?](guides/persistence.md#understand-the-stack)
- [When would direct SQLite help?](guides/persistence.md#understand-the-stack)
- [What about Realm?](guides/persistence.md#understand-the-stack)
- [What does a save actually do?](guides/persistence.md#understand-the-stack)
- [Why two different objects?](guides/persistence.md#understand-the-stack)

**[Load only what the screen needs](guides/persistence.md#load-only-what-the-screen-needs)**

- [A list of 50 orders makes hundreds of reads. Why?](guides/persistence.md#load-only-what-the-screen-needs)
- [What relationship would you model?](guides/persistence.md#load-only-what-the-screen-needs)
- [Should I replace NSFetchRequest with NSBatchFetchRequest?](guides/persistence.md#load-only-what-the-screen-needs)
- [What about a bulk delete?](guides/persistence.md#load-only-what-the-screen-needs)

**[Survive a version change](guides/persistence.md#survive-a-version-change)**

- [A new release splits pickup instructions into a door and a note. Will automatic migration infer the split?](guides/persistence.md#survive-a-version-change)
- [What if opening fails?](guides/persistence.md#survive-a-version-change)

**[Synchronize without losing a draft](guides/persistence.md#synchronize-without-losing-a-draft)**

- [How do I save offline?](guides/persistence.md#synchronize-without-losing-a-draft)
- [Two devices edit the same field. Who wins?](guides/persistence.md#synchronize-without-losing-a-draft)
- [Where does CloudKit fit?](guides/persistence.md#synchronize-without-losing-a-draft)
- [Why keep both memory and disk caches?](guides/persistence.md#synchronize-without-losing-a-draft)

[Back to topics](#interview-question-index)

## Notifications

[Open chapter](guides/notifications.md) · APNs, FCM, silent push, UNUserNotificationCenter, notification extensions

**[Separate consent from routing](guides/notifications.md#separate-consent-from-routing)**

- [What is APNs?](guides/notifications.md#separate-consent-from-routing)
- [Does a token mean the customer agreed to alerts?](guides/notifications.md#separate-consent-from-routing)
- [What if we use Firebase Cloud Messaging?](guides/notifications.md#separate-consent-from-routing)

**[Pick the right notification](guides/notifications.md#pick-the-right-notification)**

- [Local or remote?](guides/notifications.md#pick-the-right-notification)
- [What does the system manage?](guides/notifications.md#pick-the-right-notification)
- [How do alert, badge and grouping differ?](guides/notifications.md#pick-the-right-notification)
- [Can we avoid the permission prompt?](guides/notifications.md#pick-the-right-notification)

**[Read the payload](guides/notifications.md#read-the-payload)**

- [Why keep details out of the alert?](guides/notifications.md#read-the-payload)
- [Can an extension update a picture before the alert appears?](guides/notifications.md#read-the-payload)
- [Is that the same as a content extension?](guides/notifications.md#read-the-payload)

**[Treat actions as requests](guides/notifications.md#treat-actions-as-requests)**

- [How do I add an “Open order” action?](guides/notifications.md#treat-actions-as-requests)
- [What if the app is already open?](guides/notifications.md#treat-actions-as-requests)

**[Plan for missing delivery](guides/notifications.md#plan-for-missing-delivery)**

- [Can a silent push keep a database synchronized?](guides/notifications.md#plan-for-missing-delivery)
- [Is background app refresh a reliable timer?](guides/notifications.md#plan-for-missing-delivery)
- [What if the phone comes online an hour later?](guides/notifications.md#plan-for-missing-delivery)
- [How do you measure success?](guides/notifications.md#plan-for-missing-delivery)

[Back to topics](#interview-question-index)

## Platform features

[Open chapter](guides/features.md) · WidgetKit, App Groups, universal links, App Intents, ARKit, Core ML, Vision, MapKit, AVFoundation

**[Share a small snapshot](guides/features.md#share-a-small-snapshot)**

- [Can a widget read the app's singleton?](guides/features.md#share-a-small-snapshot)
- [What is an App Group?](guides/features.md#share-a-small-snapshot)
- [Would you include the door code?](guides/features.md#share-a-small-snapshot)
- [How do extensions differ?](guides/features.md#share-a-small-snapshot)

**[Schedule a widget](guides/features.md#schedule-a-widget)**

- [How would you implement a Today widget today?](guides/features.md#schedule-a-widget)
- [What does the timeline predict?](guides/features.md#schedule-a-widget)
- [How do you test it?](guides/features.md#schedule-a-widget)

**[Enter through several doors](guides/features.md#enter-through-several-doors)**

- [What should happen when someone scans a code outside the restaurant?](guides/features.md#enter-through-several-doors)
- [Universal link or deep link?](guides/features.md#enter-through-several-doors)
- [How is Handoff different?](guides/features.md#enter-through-several-doors)
- [Can Siri place the same order again?](guides/features.md#enter-through-several-doors)

**[Place an object or plot a route](guides/features.md#place-an-object-or-plot-a-route)**

- [Should I use ARKit or RealityKit?](guides/features.md#place-an-object-or-plot-a-route)
- [What happens when tracking degrades?](guides/features.md#place-an-object-or-plot-a-route)
- [How does a pickup map differ?](guides/features.md#place-an-object-or-plot-a-route)
- [Can valid coordinates still be wrong?](guides/features.md#place-an-object-or-plot-a-route)

**[Read a receipt with a model](guides/features.md#read-a-receipt-with-a-model)**

- [Do I need to train a model to read text?](guides/features.md#read-a-receipt-with-a-model)
- [Where do Create ML and Core ML fit?](guides/features.md#read-a-receipt-with-a-model)
- [How do you choose a threshold?](guides/features.md#read-a-receipt-with-a-model)
- [What about spoken instructions?](guides/features.md#read-a-receipt-with-a-model)
- [Can Natural Language replace speech recognition?](guides/features.md#read-a-receipt-with-a-model)

**[Capture and render](guides/features.md#capture-and-render)**

- [How do you record a short video?](guides/features.md#capture-and-render)
- [Why didn't my filter produce a file?](guides/features.md#capture-and-render)
- [What would you verify beyond dimensions?](guides/features.md#capture-and-render)

[Back to topics](#interview-question-index)

## RxSwift

[Open chapter](guides/rxswift.md) · Observable, Single, Maybe, Completable, DisposeBag, RxCocoa, flatMapLatest, debounce, throttle

**[Who can change the screen?](guides/rxswift.md#who-can-change-the-screen)**

- [What makes this reactive?](guides/rxswift.md#who-can-change-the-screen)
- [What should a passenger arriving late hear?](guides/rxswift.md#who-can-change-the-screen)
- [What does an operator change?](guides/rxswift.md#who-can-change-the-screen)
- [Why did the third 4 disappear?](guides/rxswift.md#who-can-change-the-screen)

**[Which result wins?](guides/rxswift.md#which-result-wins)**

- [Why can a slow search overwrite a fast one?](guides/rxswift.md#which-result-wins)
- [What if the field is cleared?](guides/rxswift.md#which-result-wins)

**[How many answers should arrive?](guides/rxswift.md#how-many-answers-should-arrive)**

- [The source already sent 42. Why is the handler still waiting?](guides/rxswift.md#how-many-answers-should-arrive)

**[Why did retry stop working?](guides/rxswift.md#why-did-retry-stop-working)**

- [Why two attempts instead of three on the first tap?](guides/rxswift.md#why-did-retry-stop-working)

**[Who owns the binding?](guides/rxswift.md#who-owns-the-binding)**

- [How does this reach UIKit?](guides/rxswift.md#who-owns-the-binding)
- [Which scheduler moves the work?](guides/rxswift.md#who-owns-the-binding)
- [Why is the old cell still updating?](guides/rxswift.md#who-owns-the-binding)
- [Why did the controller never deallocate?](guides/rxswift.md#who-owns-the-binding)

[Back to topics](#interview-question-index)

## Testing

[Open chapter](guides/testing.md) · XCTest, XCUITest, TDD, mocks, stubs, async tests, snapshot testing

**[Make the bug deterministic](guides/testing.md#make-the-bug-deterministic)**

- [What makes this a unit test?](guides/testing.md#make-the-bug-deterministic)
- [What does Arrange, Act, Assert buy us?](guides/testing.md#make-the-bug-deterministic)
- [How would you use TDD?](guides/testing.md#make-the-bug-deterministic)
- [Black box or white box?](guides/testing.md#make-the-bug-deterministic)

**[Replace the smallest dependency](guides/testing.md#replace-the-smallest-dependency)**

- [How do I test a network request without a real service?](guides/testing.md#replace-the-smallest-dependency)
- [Which kind of double did we use?](guides/testing.md#replace-the-smallest-dependency)
- [What can still fail?](guides/testing.md#replace-the-smallest-dependency)

**[Control time and completion](guides/testing.md#control-time-and-completion)**

- [Should I sleep for a second?](guides/testing.md#control-time-and-completion)
- [What does this prove?](guides/testing.md#control-time-and-completion)
- [How do you test retries without waiting minutes?](guides/testing.md#control-time-and-completion)

**[Check the storage boundary](guides/testing.md#check-the-storage-boundary)**

- [Why did the unit suite pass while relaunch lost data?](guides/testing.md#check-the-storage-boundary)
- [Why a fresh directory for each test?](guides/testing.md#check-the-storage-boundary)

**[Check what the customer sees](guides/testing.md#check-what-the-customer-sees)**

- [How would I write an XCUITest?](guides/testing.md#check-what-the-customer-sees)
- [Is an accessibility identifier enough?](guides/testing.md#check-what-the-customer-sees)
- [Where should I test a UIKit controller?](guides/testing.md#check-what-the-customer-sees)
- [What about SwiftUI?](guides/testing.md#check-what-the-customer-sees)
- [Snapshot or end-to-end?](guides/testing.md#check-what-the-customer-sees)

**[Decide what should block a release](guides/testing.md#decide-what-should-block-a-release)**

- [Is 100% line coverage enough?](guides/testing.md#decide-what-should-block-a-release)
- [How do you measure performance?](guides/testing.md#decide-what-should-block-a-release)
- [What goes into continuous integration?](guides/testing.md#decide-what-should-block-a-release)
- [Why automate at all?](guides/testing.md#decide-what-should-block-a-release)

[Back to topics](#interview-question-index)

## Debugging

[Open chapter](guides/debugging.md) · LLDB, breakpoints, OSLog, dSYM, symbolication, crash reports, Crashlytics

**[Stop on the interesting event](guides/debugging.md#stop-on-the-interesting-event)**

- [Where would you put the first breakpoint?](guides/debugging.md#stop-on-the-interesting-event)
- [What is LLDB doing?](guides/debugging.md#stop-on-the-interesting-event)
- [Why did po return less information than p?](guides/debugging.md#stop-on-the-interesting-event)
- [Should I install extra commands?](guides/debugging.md#stop-on-the-interesting-event)

**[Follow the missing view](guides/debugging.md#follow-the-missing-view)**

- [Is the label empty or hidden?](guides/debugging.md#follow-the-missing-view)
- [What does an Auto Layout warning tell you?](guides/debugging.md#follow-the-missing-view)
- [Which constraint should lose?](guides/debugging.md#follow-the-missing-view)

**[Explain the slowdown](guides/debugging.md#explain-the-slowdown)**

- [Why does the fifth retry take longer?](guides/debugging.md#explain-the-slowdown)
- [How do I simulate a weak connection?](guides/debugging.md#explain-the-slowdown)
- [Which instrument should I reach for?](guides/debugging.md#explain-the-slowdown)

**[Keep evidence without keeping customer data](guides/debugging.md#keep-evidence-without-keeping-customer-data)**

- [What is the difference between a print and structured logging?](guides/debugging.md#keep-evidence-without-keeping-customer-data)
- [Why these fields?](guides/debugging.md#keep-evidence-without-keeping-customer-data)

**[Turn a crash into a regression test](guides/debugging.md#turn-a-crash-into-a-regression-test)**

- [What is in a crash report?](guides/debugging.md#turn-a-crash-into-a-regression-test)
- [Why are the frames just addresses?](guides/debugging.md#turn-a-crash-into-a-regression-test)
- [How would you add crash reporting?](guides/debugging.md#turn-a-crash-into-a-regression-test)
- [What goes into the issue?](guides/debugging.md#turn-a-crash-into-a-regression-test)

[Back to topics](#interview-question-index)

## Performance

[Open chapter](guides/performance.md) · Time Profiler, Instruments, launch time, FPS, image cache, prefetching, energy

**[Start with a trace](guides/performance.md#start-with-a-trace)**

- [How would you use Instruments?](guides/performance.md#start-with-a-trace)
- [What does a frame meter miss?](guides/performance.md#start-with-a-trace)
- [How do you locate CPU cost?](guides/performance.md#start-with-a-trace)
- [What if CPU use rises with every visit?](guides/performance.md#start-with-a-trace)

**[Move work without hiding it](guides/performance.md#move-work-without-hiding-it)**

- [What is a fast launch?](guides/performance.md#move-work-without-hiding-it)
- [How do you shorten the critical path?](guides/performance.md#move-work-without-hiding-it)
- [Can splitting code reduce download size?](guides/performance.md#move-work-without-hiding-it)

**[Keep work ahead of the finger](guides/performance.md#keep-work-ahead-of-the-finger)**

- [Why are thumbnails slow on fast Wi-Fi?](guides/performance.md#keep-work-ahead-of-the-finger)
- [What is progressive loading?](guides/performance.md#keep-work-ahead-of-the-finger)
- [How far ahead should prefetch run?](guides/performance.md#keep-work-ahead-of-the-finger)
- [Why did a height cache break after a font change?](guides/performance.md#keep-work-ahead-of-the-finger)

**[Spend fewer wakeups](guides/performance.md#spend-fewer-wakeups)**

- [Why did the battery regress while response time improved?](guides/performance.md#spend-fewer-wakeups)
- [How do I reduce request cost?](guides/performance.md#spend-fewer-wakeups)
- [Should every request go in a batch?](guides/performance.md#spend-fewer-wakeups)

**[Make database work visible](guides/performance.md#make-database-work-visible)**

- [Why is an indexed screen still slow?](guides/performance.md#make-database-work-visible)
- [What does NSFetchedResultsController contribute?](guides/performance.md#make-database-work-visible)
- [How do you import ten thousand records?](guides/performance.md#make-database-work-visible)
- [When would you denormalize?](guides/performance.md#make-database-work-visible)

[Back to topics](#interview-question-index)

## Security

[Open chapter](guides/security.md) · Keychain, Face ID, OAuth, PKCE, certificate pinning, CryptoKit, OWASP

**[Decide what a lock protects](guides/security.md#decide-what-a-lock-protects)**

- [What belongs in Keychain?](guides/security.md#decide-what-a-lock-protects)
- [Which accessibility policy fits?](guides/security.md#decide-what-a-lock-protects)
- [Does a successful Face ID prompt protect the stored item?](guides/security.md#decide-what-a-lock-protects)
- [Is the Secure Enclave a database?](guides/security.md#decide-what-a-lock-protects)

**[Keep a session from returning](guides/security.md#keep-a-session-from-returning)**

- [What does OAuth give a native app?](guides/security.md#keep-a-session-from-returning)
- [Where does the password go?](guides/security.md#keep-a-session-from-returning)
- [What if five requests hit an expired token?](guides/security.md#keep-a-session-from-returning)
- [What is missing from the example?](guides/security.md#keep-a-session-from-returning)

**[Protect the route and the payload](guides/security.md#protect-the-route-and-the-payload)**

- [Why use HTTPS if the customer already signed in?](guides/security.md#protect-the-route-and-the-payload)
- [Should every app pin certificates?](guides/security.md#protect-the-route-and-the-payload)
- [Symmetric or asymmetric?](guides/security.md#protect-the-route-and-the-payload)

**[Decide what the client can know](guides/security.md#decide-what-the-client-can-know)**

- [Can I hide a privileged API key in a configuration file?](guides/security.md#decide-what-the-client-can-know)
- [Which guarantees come from signing and sandboxing?](guides/security.md#decide-what-the-client-can-know)
- [What about jailbreak detection, reverse engineering and obfuscation?](guides/security.md#decide-what-the-client-can-know)
- [How does a widget receive a receipt safely?](guides/security.md#decide-what-the-client-can-know)

**[Validate at the boundary](guides/security.md#validate-at-the-boundary)**

- [Why validate input when Swift is typed?](guides/security.md#validate-at-the-boundary)
- [How does this translate to SQLite?](guides/security.md#validate-at-the-boundary)
- [What can I log?](guides/security.md#validate-at-the-boundary)

**[Review a release](guides/security.md#review-a-release)**

- [How would you use the OWASP Mobile Top 10 in an interview?](guides/security.md#review-a-release)
- [What does a third-party SDK change?](guides/security.md#review-a-release)

[Back to topics](#interview-question-index)

## Code quality

[Open chapter](guides/quality.md) · SOLID, DRY, KISS, YAGNI, code review, SwiftLint, technical debt

**[Review the promise](guides/quality.md#review-the-promise)**

- [Can a change satisfy one principle and still be bad?](guides/quality.md#review-the-promise)
- [What is still missing?](guides/quality.md#review-the-promise)

**[Decide what to simplify](guides/quality.md#decide-what-to-simplify)**

- [How do DRY, KISS and YAGNI interact?](guides/quality.md#decide-what-to-simplify)
- [What smells deserve attention?](guides/quality.md#decide-what-to-simplify)
- [When is a change a refactor?](guides/quality.md#decide-what-to-simplify)

**[Pay down the right debt](guides/quality.md#pay-down-the-right-debt)**

- [Is every imperfection technical debt?](guides/quality.md#pay-down-the-right-debt)
- [When should I refactor?](guides/quality.md#pay-down-the-right-debt)
- [How does pair programming differ from review?](guides/quality.md#pay-down-the-right-debt)
- [What would a useful review comment say?](guides/quality.md#pay-down-the-right-debt)

**[Automate the mechanical parts](guides/quality.md#automate-the-mechanical-parts)**

- [What belongs in a convention?](guides/quality.md#automate-the-mechanical-parts)
- [What if the first lint run finds thousands of issues?](guides/quality.md#automate-the-mechanical-parts)

**[Document what callers can rely on](guides/quality.md#document-what-callers-can-rely-on)**

- [What belongs in Quick Help?](guides/quality.md#document-what-callers-can-rely-on)
- [When would you delete a comment?](guides/quality.md#document-what-callers-can-rely-on)

**[Leave a usable history](guides/quality.md#leave-a-usable-history)**

- [How should a commit read?](guides/quality.md#leave-a-usable-history)
- [How should branches work?](guides/quality.md#leave-a-usable-history)

[Back to topics](#interview-question-index)

## CI and delivery

[Open chapter](guides/delivery.md) · CI/CD, Fastlane, GitHub Actions, Jenkins, Bitrise, signing, rollback

**[Trace the artifact](guides/delivery.md#trace-the-artifact)**

- [Where does CI end?](guides/delivery.md#trace-the-artifact)
- [How would you create the first iOS pipeline?](guides/delivery.md#trace-the-artifact)
- [Can a simulator binary be promoted?](guides/delivery.md#trace-the-artifact)
- [Is that a security check?](guides/delivery.md#trace-the-artifact)

**[Pick an orchestrator](guides/delivery.md#pick-an-orchestrator)**

- [Do we need Fastlane if we have GitHub Actions?](guides/delivery.md#pick-an-orchestrator)
- [What goes in a lane?](guides/delivery.md#pick-an-orchestrator)
- [Why can automated screenshots look wrong?](guides/delivery.md#pick-an-orchestrator)

**[Protect the signing boundary](guides/delivery.md#protect-the-signing-boundary)**

- [Should a pull request have the same credentials as release automation?](guides/delivery.md#protect-the-signing-boundary)
- [How does match help?](guides/delivery.md#protect-the-signing-boundary)
- [How do you avoid the staging incident?](guides/delivery.md#protect-the-signing-boundary)
- [What if two jobs reserve the same build number?](guides/delivery.md#protect-the-signing-boundary)

**[Speed up feedback without hiding failures](guides/delivery.md#speed-up-feedback-without-hiding-failures)**

- [What should we cache?](guides/delivery.md#speed-up-feedback-without-hiding-failures)
- [How do I diagnose a 20-minute check?](guides/delivery.md#speed-up-feedback-without-hiding-failures)
- [Which tests can run together?](guides/delivery.md#speed-up-feedback-without-hiding-failures)
- [What would a dashboard show?](guides/delivery.md#speed-up-feedback-without-hiding-failures)

**[Promote and recover](guides/delivery.md#promote-and-recover)**

- [Are a tag, release and app version the same?](guides/delivery.md#promote-and-recover)
- [What about semantic versioning?](guides/delivery.md#promote-and-recover)
- [How would you automate TestFlight?](guides/delivery.md#promote-and-recover)
- [Can I roll back an installed build by reverting Git?](guides/delivery.md#promote-and-recover)

[Back to topics](#interview-question-index)

## App Store distribution

[Open chapter](guides/distribution.md) · TestFlight, StoreKit, purchases, entitlement, subscriptions, app review, provisioning

**[Identify the build](guides/distribution.md#identify-the-build)**

- [What does signing prove?](guides/distribution.md#identify-the-build)
- [How do you obtain a distribution identity?](guides/distribution.md#identify-the-build)
- [What about notifications?](guides/distribution.md#identify-the-build)
- [How can staging accidentally ship?](guides/distribution.md#identify-the-build)

**[Run a useful beta](guides/distribution.md#run-a-useful-beta)**

- [How do you use TestFlight?](guides/distribution.md#run-a-useful-beta)
- [Internal or external?](guides/distribution.md#run-a-useful-beta)
- [What did a successful beta prove?](guides/distribution.md#run-a-useful-beta)

**[Submit and recover](guides/distribution.md#submit-and-recover)**

- [Where does App Store Connect fit?](guides/distribution.md#submit-and-recover)
- [How long does review take?](guides/distribution.md#submit-and-recover)
- [The app was rejected. Now what?](guides/distribution.md#submit-and-recover)

**[Separate payment from access](guides/distribution.md#separate-payment-from-access)**

- [What product is being sold?](guides/distribution.md#separate-payment-from-access)
- [How do you deliver a StoreKit purchase?](guides/distribution.md#separate-payment-from-access)
- [What does receipt validation mean today?](guides/distribution.md#separate-payment-from-access)
- [Where does this break?](guides/distribution.md#separate-payment-from-access)
- [How would you diagnose a subscriber stuck on the paywall?](guides/distribution.md#separate-payment-from-access)
- [Can a promotional offer unlock access directly?](guides/distribution.md#separate-payment-from-access)

**[Explain the listing](guides/distribution.md#explain-the-listing)**

- [How do I make a good screenshot?](guides/distribution.md#explain-the-listing)
- [What is App Store optimization?](guides/distribution.md#explain-the-listing)
- [How do you know a new first screenshot helped?](guides/distribution.md#explain-the-listing)

**[Decide what ships](guides/distribution.md#decide-what-ships)**

- [What does bundle mean here?](guides/distribution.md#decide-what-ships)
- [Why does a customer's download differ from the archive?](guides/distribution.md#decide-what-ships)
- [How should optional maps or lessons arrive?](guides/distribution.md#decide-what-ships)
- [A device lacks the feature. Should installation fail?](guides/distribution.md#decide-what-ships)

[Back to topics](#interview-question-index)

## System design

[Open chapter](guides/design.md) · feed, chat, video, location, offline-first, upload, shopping cart, banking

**[Draw the first read and write](guides/design.md#draw-the-first-read-and-write)**

- [Where should I start?](guides/design.md#draw-the-first-read-and-write)
- [When does offline-first break?](guides/design.md#draw-the-first-read-and-write)

**[A photo feed becomes a news reader](guides/design.md#a-photo-feed-becomes-a-news-reader)**

- [What belongs on the phone?](guides/design.md#a-photo-feed-becomes-a-news-reader)
- [Why did a post appear twice?](guides/design.md#a-photo-feed-becomes-a-news-reader)
- [Where does this example stop?](guides/design.md#a-photo-feed-becomes-a-news-reader)
- [What about images and uploads?](guides/design.md#a-photo-feed-becomes-a-news-reader)

**[A message becomes a call](guides/design.md#a-message-becomes-a-call)**

- [How do you support chat?](guides/design.md#a-message-becomes-a-call)
- [WebSocket or push?](guides/design.md#a-message-becomes-a-call)
- [Can we send a video call over the same chat channel?](guides/design.md#a-message-becomes-a-call)
- [What changes for a recorded lecture?](guides/design.md#a-message-becomes-a-call)

**[A driver app becomes a fitness tracker](guides/design.md#a-driver-app-becomes-a-fitness-tracker)**

- [Which location is current?](guides/design.md#a-driver-app-becomes-a-fitness-tracker)
- [What should run in the background?](guides/design.md#a-driver-app-becomes-a-fitness-tracker)
- [Can we reuse that pipeline for a workout?](guides/design.md#a-driver-app-becomes-a-fitness-tracker)

**[A product search becomes a checkout](guides/design.md#a-product-search-becomes-a-checkout)**

- [How do we find an item while typing?](guides/design.md#a-product-search-becomes-a-checkout)
- [How do two devices share a basket?](guides/design.md#a-product-search-becomes-a-checkout)
- [Is a timeout a declined payment?](guides/design.md#a-product-search-becomes-a-checkout)

**[A checkout becomes a banking app](guides/design.md#a-checkout-becomes-a-banking-app)**

- [Can a balance be optimistic?](guides/design.md#a-checkout-becomes-a-banking-app)
- [Should we build face recognition?](guides/design.md#a-checkout-becomes-a-banking-app)
- [What analytics actually helps?](guides/design.md#a-checkout-becomes-a-banking-app)

[Back to topics](#interview-question-index)

## Fintech

[Open chapter](guides/fintech.md) · payments, PCI DSS, 3DS, KYC, AML, Apple Pay, rounding, reconciliation

**[Survive an unknown outcome](guides/fintech.md#survive-an-unknown-outcome)**

- [What does secure payment processing look like?](guides/fintech.md#survive-an-unknown-outcome)
- [What is tokenization?](guides/fintech.md#survive-an-unknown-outcome)
- [Where does 3-D Secure fit?](guides/fintech.md#survive-an-unknown-outcome)
- [Where is the actual guarantee?](guides/fintech.md#survive-an-unknown-outcome)

**[Reconcile the ledger](guides/fintech.md#reconcile-the-ledger)**

- [What is double-entry bookkeeping?](guides/fintech.md#reconcile-the-ledger)
- [What should history show?](guides/fintech.md#reconcile-the-ledger)
- [What if a webhook arrives twice or before the client returns?](guides/fintech.md#reconcile-the-ledger)
- [What does instant mean?](guides/fintech.md#reconcile-the-ledger)

**[Preserve the smallest unit](guides/fintech.md#preserve-the-smallest-unit)**

- [Why did splitting a bill lose a penny?](guides/fintech.md#preserve-the-smallest-unit)
- [What did we assume?](guides/fintech.md#preserve-the-smallest-unit)
- [Decimal or NSDecimalNumber?](guides/fintech.md#preserve-the-smallest-unit)
- [Which exchange rate?](guides/fintech.md#preserve-the-smallest-unit)

**[Verify the person and intent](guides/fintech.md#verify-the-person-and-intent)**

- [Is a Face ID success enough to send money?](guides/fintech.md#verify-the-person-and-intent)
- [What do KYC and AML mean for the app?](guides/fintech.md#verify-the-person-and-intent)
- [How would you design document verification?](guides/fintech.md#verify-the-person-and-intent)
- [How do you handle suspected fraud?](guides/fintech.md#verify-the-person-and-intent)

**[Compare payment channels](guides/fintech.md#compare-payment-channels)**

- [QR or NFC?](guides/fintech.md#compare-payment-channels)
- [How does Apple Pay fit?](guides/fintech.md#compare-payment-channels)
- [Does a wallet pass move money?](guides/fintech.md#compare-payment-channels)
- [What about recurring payments and escrow?](guides/fintech.md#compare-payment-channels)

**[Keep market data separate from execution](guides/fintech.md#keep-market-data-separate-from-execution)**

- [How do you display rapidly changing prices?](guides/fintech.md#keep-market-data-separate-from-execution)
- [Can I coalesce order updates too?](guides/fintech.md#keep-market-data-separate-from-execution)

[Back to topics](#interview-question-index)

## Large-scale systems

[Open chapter](guides/scale.md) · feature flags, remote config, A/B testing, canary, GDPR, CCPA, analytics, cohorts

**[Scale the right resource](guides/scale.md#scale-the-right-resource)**

- [What changes at a million users?](guides/scale.md#scale-the-right-resource)
- [Which performance measurements matter?](guides/scale.md#scale-the-right-resource)
- [Would obfuscation help?](guides/scale.md#scale-the-right-resource)

**[Roll out without losing control](guides/scale.md#roll-out-without-losing-control)**

- [What belongs in remote configuration?](guides/scale.md#roll-out-without-losing-control)
- [What is a canary?](guides/scale.md#roll-out-without-losing-control)
- [Why accept a bucket as input?](guides/scale.md#roll-out-without-losing-control)
- [What can dynamic content change?](guides/scale.md#roll-out-without-losing-control)

**[Design an experiment you can interpret](guides/scale.md#design-an-experiment-you-can-interpret)**

- [A/B test or rollout?](guides/scale.md#design-an-experiment-you-can-interpret)
- [What does engagement mean?](guides/scale.md#design-an-experiment-you-can-interpret)
- [Segment or cohort?](guides/scale.md#design-an-experiment-you-can-interpret)
- [Why count sessions rather than reports?](guides/scale.md#design-an-experiment-you-can-interpret)

**[Make recommendations optional](guides/scale.md#make-recommendations-optional)**

- [How do you personalize a home screen?](guides/scale.md#make-recommendations-optional)
- [Should inference run on the device?](guides/scale.md#make-recommendations-optional)
- [What changes for generated suggestions?](guides/scale.md#make-recommendations-optional)

**[Account for every copy of data](guides/scale.md#account-for-every-copy-of-data)**

- [How do you instrument analytics?](guides/scale.md#account-for-every-copy-of-data)
- [Is one consent toggle enough?](guides/scale.md#account-for-every-copy-of-data)
- [What happens after withdrawal?](guides/scale.md#account-for-every-copy-of-data)
- [How do I implement deletion?](guides/scale.md#account-for-every-copy-of-data)

**[Align platforms without copying screens](guides/scale.md#align-platforms-without-copying-screens)**

- [What must match between iOS and Android?](guides/scale.md#align-platforms-without-copying-screens)

[Back to topics](#interview-question-index)

## Behavioral interview

[Open chapter](guides/behavioral.md) · mentoring, influence, conflict, leadership

**[Start with one disputed decision](guides/behavioral.md#start-with-one-disputed-decision)**

- [Why does this answer hold up?](guides/behavioral.md#start-with-one-disputed-decision)

**[Practice three harder prompts](guides/behavioral.md#practice-three-harder-prompts)**

- [Tell me about a mistake.](guides/behavioral.md#practice-three-harder-prompts)
- [Tell me about influence without authority.](guides/behavioral.md#practice-three-harder-prompts)
- [Tell me about mentoring.](guides/behavioral.md#practice-three-harder-prompts)

[Back to topics](#interview-question-index)

## Mock interview

[Open chapter](guides/order-tracking-interview.md) · fresher, junior, mid-level, senior, staff, principal

**[Fresher](guides/order-tracking-interview.md#fresher)**

- [What should the screen show before the first response?](guides/order-tracking-interview.md#fresher)
- [The network fails. What can you honestly tell the customer?](guides/order-tracking-interview.md#fresher)

**[Junior](guides/order-tracking-interview.md#junior)**

- [A reused cell displays the wrong order. Where would you look?](guides/order-tracking-interview.md#junior)
- [You already cancel the request on reuse. How can it still happen?](guides/order-tracking-interview.md#junior)

**[Mid-level](guides/order-tracking-interview.md#mid-level)**

- [Two sources report different statuses for the same order. Which wins?](guides/order-tracking-interview.md#mid-level)
- [A push notification arrives after a refresh. Is it newer?](guides/order-tracking-interview.md#mid-level)

**[Senior](guides/order-tracking-interview.md#senior)**

- [How would you ship the fix to clients with old cached records?](guides/order-tracking-interview.md#senior)
- [Halfway through rollout, the new endpoint starts returning malformed revisions.](guides/order-tracking-interview.md#senior)

**[Staff](guides/order-tracking-interview.md#staff)**

- [iOS, Android and support show different statuses. Who owns the fix?](guides/order-tracking-interview.md#staff)
- [Android cannot migrate this quarter.](guides/order-tracking-interview.md#staff)

**[Principal](guides/order-tracking-interview.md#principal)**

- [Should the company fund a shared synchronization platform?](guides/order-tracking-interview.md#principal)
- [Three teams report similar incidents. One handles irreversible operations.](guides/order-tracking-interview.md#principal)

[Back to topics](#interview-question-index)
