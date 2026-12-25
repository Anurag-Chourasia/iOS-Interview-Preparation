# Turn a real decision into an interview answer

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#behavioral-interview)

Pick one incident you can describe without revealing customer, employer or colleague information. A classroom project, open-source contribution or personal app is enough. Use the example below for practice only. Never present it as your own work.

## Start with one disputed decision

**Prompt** — Tell me about a time someone disagreed with your technical recommendation.

A fictional checkout team disagrees about delaying a release. One engineer wants to replace the networking layer. Another wants to retry every failed request. The interviewer asks why you chose a smaller fix.

<details>
<summary>Compare a worked answer</summary>

“In the release candidate, an older save response could clear a newer edit. I owned the screen state. My teammate suspected transport retries, so we replayed the same two successful replies in reverse order. The bug reproduced without a network failure. I proposed checking the edit revision when applying a reply and keeping the transport unchanged. We added a regression test for the stale reply and a second test for a valid reply. The failure stopped reproducing in that test. We still needed production monitoring to know how often customers encountered it.”

</details>

**Why does this answer hold up?** It identifies the competing explanation, the observation that changed the decision and the limit of the evidence. A passing test proves less than a measured production improvement. If you have no production figures, state what you actually observed.

**Follow-up** — What evidence would have changed your mind? If the client sent two distinct purchase operations for one tap, suppressing a stale label would leave a business failure untouched. Trace operation identity through the service before declaring the incident resolved.

## Increase the scope

| Round | Interviewer follow-up | Evidence to bring |
|---|---|---|
| Fresher | What did you misunderstand initially? | A tiny reproduction and the corrected mental model |
| Junior | How did you keep the bug from coming back? | A test that failed before the fix |
| Mid-level | What alternative did you reject? | The trade-off, who it affected and when you would revisit it |
| Senior | How did you handle rollout risk? | A fallback, monitoring signal and named decision owner |
| Staff | How did you persuade another team? | Their constraint, a shared contract and a migration path |
| Principal | What did you choose not to fund? | Opportunity cost, strategic risk and a condition for reversing the decision |

## Practice three harder prompts

**Tell me about a mistake.** Describe your original assumption, its impact and what you did immediately. Explain how a later workflow change reduced recurrence. Avoid turning the story into an account of a teammate's shortcomings.

**Tell me about influence without authority.** Name the stakeholder who had a legitimate reason to disagree. Explain what you changed after hearing them. If adoption was partial, identify who still had a problem and why.

**Tell me about mentoring.** Describe a decision the other engineer could make independently afterward. Reviewing their code faster is weaker evidence than showing how they learned to diagnose the next issue themselves.

## Score a rehearsal

Give yourself one point for each answer you can support with a specific observation.

- What consequence mattered to the customer or team?
- Which decision did you personally own?
- What alternative could a reasonable engineer have chosen?
- What result did you verify, and what remains uncertain?
- What will you do differently next time?

Repeat the weakest part with a partner. Ask them to interrupt once with “How do you know?” Then run the [technical mock interview](order-tracking-interview.md).

---

**Check yourself** — What evidence changed your own position in a disagreement, and what did you personally do next?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Large-scale systems](scale.md) · [Next · Mock interview](order-tracking-interview.md)
