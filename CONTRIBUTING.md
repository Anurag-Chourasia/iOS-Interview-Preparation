# Help improve the guide

**The easiest contribution is a counterexample.** Open a correction issue, link the heading and describe one input where the answer fails. For a compiler or SDK issue include the relevant versions, target and actual diagnostic. Remove personal information first.

## Propose a change

1. Start with a small branch from main. Keep one teaching point per pull request.
2. State the question, explain what a caller can rely on, then give a case that changes the answer. Include a small Swift example or trace when it makes the distinction easier to see.
3. Use your own words and examples. Link primary documentation for version-sensitive claims. Identify the tested environment and any assumptions. Exclude confidential interview material, employer code, customer data and copied tutorials.
4. Run changed snippets, check the links and inspect the rendered Markdown. Describe what you verified and what still needs a device, account or service.
5. Add links from the relevant study path. Keep the existing examples reachable when renaming a heading.

By contributing, you confirm you can share the submission under the repository's [MIT license](LICENSE). External references retain their own terms.

## Review priorities

Reviewers should reproduce reported failures, check technical claims against the cited version, inspect diffs for sensitive content and verify accessibility of examples. Prioritize broken code, unsafe advice and misleading answers. When a new toolchain changes behavior, document the affected version and update the smallest example that demonstrates it.

Use synthetic inputs in public issues. Never post credentials, private crash reports, provisioning files or signing keys.

## Automatic checks

Pull requests run guide and Swift checks. The guide job verifies local links, compares the study plans with the tracker and tests progress in two browser tabs. The Swift check runs the practice package and the 41 standalone exercises. For a failure, open the failed job and look for the chapter, question ID or test that failed.
