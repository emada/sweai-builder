# Automated semantic review

Static gates are necessary but cannot prove that a change satisfies product intent, uses sound abstractions, or tests the right behaviour. Every pull request therefore passes through an automated semantic-review convergence loop before it is presented for human merge approval. The primary semantic reviewer is a specialized Claude reviewer agent, not the implementation agent and not a quota-dependent GitHub feature.

## Required review layers

1. **Machine gates** enforce deterministic requirements such as types, tests, coverage, architecture, security, privacy, dependencies, and build integrity.
2. **Specialized Claude review** runs in a fresh evaluation context and inspects the actual current-head diff against `SPEC.md`, `PLAN.md`, repository instructions, and applicable risk documents. The implementer must not be the only semantic evaluator of its own work.
3. **Provider review** is supplementary and disabled by default. Request GitHub Copilot or another provider reviewer only when `EXECUTION.md` explicitly authorizes it and its quota or cost policy permits use. Provider review supplements the Claude reviewer; it never replaces it.
4. **Human merge review** owns product direction, risk acceptance, and the final integration decision. It is not the normal place to discover routine defects or manually process reviewer comments.

A read-only reviewer agent is an evaluation mechanism, not an implementation fleet. It is required before implementation-fleet readiness is established and does not consume an implementation-fleet slot conceptually.

## Recurring classes the reviewer must look for

Three defect shapes recurred throughout the first product to record them, and
are invisible to static gates. Check each explicitly rather than hoping the diff
makes them obvious.

1. **A claim without a check.** Any sentence in the diff — commit message,
   document, comment — that asserts what the code does, where nothing verifies
   it. Apply `contract:02-quality/06-claim-accuracy.md`.
2. **A guard that cannot fail.** A test, gate, assertion, or regular expression
   that passes because it matches nothing. Ask what would have to change for it
   to report a failure, and prefer to try it. Apply
   `contract:02-quality/04-control-effectiveness.md`.
3. **A result that lands after the user moved on.** Any asynchronous work whose
   result writes to shared state needs an answer to "what if the user did
   something else while this was in flight?" — and the answer must be wired, not
   described in a comment. A cancel function that nothing calls is not a guard.

## Claude reviewer isolation

The reviewer is a Claude Code custom subagent defined at `.claude/agents/semantic-reviewer.md`, generated from `templates/project-root/.claude/agents/semantic-reviewer.md`. It runs with:

- a fresh, isolated context;
- no implementation assignment;
- an initially read-only review;
- high reasoning effort;
- access to read and search tools plus safe verification commands;
- no permission to edit files, create commits, push, resolve conversations, or accept risk during its initial review.

Operating rules:

- Use the review task under `templates/REVIEW_TASK.md`.
- Give the reviewer the base SHA, the exact current head SHA, the actual diff, approved product artifacts, gates, and applicable risk documents.
- Do not prime it with the implementer's conclusion. Implementation summaries may be context, never the evidence source.
- The reviewer reports findings; the lead agent or orchestrator owns corrections.
- After corrections, review the new head. A pass on an obsolete commit is not evidence, regardless of how small the correction was. A `P3` fix still moves the head, and the verdict for the previous head does not transfer to it.
- Post or update a concise English review summary on the pull request when external comments are authorized.

## Review inputs

Collect the packet before invoking the reviewer, using `06-tools/evidence/collect-review-evidence.sh`. It runs allowlisted read-only commands and writes a fixed-schema directory, so every round starts from the same shape and the review stays reconstructable afterwards. A packet assembled ad hoc makes round 3 and round 5 incomparable.

The reviewer must inspect:

- the actual base-to-head diff;
- the exact current head SHA;
- `SPEC.md`;
- `PLAN.md`;
- `EXECUTION.md`;
- repository instructions;
- architecture decisions under `docs/architecture/`;
- quality-gate evidence in `docs/quality/gates.md`;
- the security threat model;
- the privacy and GDPR assessment;
- documentation and language-policy compliance.

## Review scope

Review the actual diff and supporting evidence, not only the implementer's summary. Evaluate at least:

- intent and acceptance-criteria alignment;
- correctness, edge cases, failure handling, and state transitions;
- architecture boundaries, coupling, unnecessary complexity, and duplication;
- whether tests would detect plausible regressions rather than merely execute code;
- security, privacy, GDPR, secrets, dependency, and data-flow impact;
- accessibility, performance, observability, operations, and rollback when applicable;
- inaccurate documentation, commands, links, comments, or claimed evidence;
- accidental scope expansion, dead code, and misleading abstractions;
- non-English committed or provider-published engineering artifacts;
- submodule integrity when `.ai-engineering` changes: mode `160000`, a reachable pinned commit, both readable loader layers, and no symlink or vendored `.bootstrap/` copy.
- the three recurring classes named above: a claim without a check, a guard that cannot fail, and a result that lands after the user moved on.

## Report contract

The report is written in English and begins with this exact header:

```text
Reviewed base: BASE_SHA
Reviewed head: HEAD_SHA
Verdict: PASS | CHANGES_REQUIRED
```

Findings are ordered by `P0 Critical`, `P1 High`, `P2 Medium`, then `P3 Low`. Each finding states:

- file and line;
- failure scenario;
- concrete evidence;
- severity;
- smallest safe correction;
- missing regression evidence where applicable.

When the review produces no findings, the report keeps the header and adds the verdict:

```text
Reviewed base: <base sha>
Reviewed head: <head sha>
Verdict: PASS

No findings.
```

The header is required in every report, including this one. `06-tools/github/publish-claude-review.sh` refuses a report without `Reviewed head:`, because a verdict that does not name the commit it judged cannot be bound to one.

Do not report style issues already enforced by formatters or linters. Do not publish secrets or raw internal reasoning.

## Finding lifecycle

Every finding, including comments from external reviewers, receives exactly one disposition:

- **Fix**: the finding is valid; make the smallest safe correction and add or improve verification.
- **Already satisfied**: provide concrete evidence from the current commit.
- **False positive**: explain why the finding does not apply, with code or test evidence.
- **Deferred**: allowed only for a non-blocking issue with an explicit tracked follow-up, rationale, owner, and boundary.
- **Escalate**: a material product, architecture, security, privacy, legal, or cost decision is outside the approved contract.

Never apply a suggested patch merely because a reviewer generated it. Validate the underlying claim first. Never dismiss or resolve a valid finding without correcting it.

## Severity and blocking policy

| Severity    | Meaning                                                                                                | Merge effect                                            |
| ----------- | ------------------------------------------------------------------------------------------------------ | ------------------------------------------------------- |
| P0 Critical | Exploitable security/privacy failure, data loss, destructive behaviour, or fundamentally wrong outcome | Block and escalate immediately                          |
| P1 High     | Likely correctness, security, privacy, architecture, or acceptance-criteria failure                    | Block until fixed                                       |
| P2 Medium   | Material maintainability, verification, operability, accessibility, or documentation defect            | Block until fixed or explicitly accepted by the human   |
| P3 Low      | Minor clarity, consistency, or optional improvement                                                    | Fix when safely in scope, otherwise explain and resolve |

Provider labels such as Critical, High, Medium, and Low map to P0, P1, P2, and P3 unless repository policy defines a stricter mapping.

## Convergence loop

Every pull-request head goes through this loop:

1. The implementation agent finishes the current coherent change.
2. Deterministic local gates run.
3. The branch is pushed and CI and preview checks start when authorized.
4. The specialized Claude reviewer reviews the exact current head.
5. The lead agent validates every finding rather than blindly accepting suggestions.
6. Every finding receives exactly one disposition: Fix, Already satisfied, False positive, Deferred, or Escalate.
7. Valid findings are fixed with appropriate regression evidence.
8. Deterministic gates run again.
9. Corrections are committed and pushed.
10. The independent Claude reviewer reviews the new head again.
11. Repeat until the current head receives `PASS`, no blocking finding remains, required checks are green, every authorized external review thread has a valid disposition, and addressed external conversations are resolved.

Fetch provider review submissions, inline comments, and unresolved threads through authenticated tooling as part of step 5 when provider review is authorized. Normalize duplicates before classification. Reply in English with concise evidence and resolve only threads whose findings have been addressed or disproven.

Group related fixes into coherent pushes where practical. Avoid one push per comment when a single verified correction batch reduces review noise and optional provider AI-credit consumption.

## Ownership boundary

The implementation agent must not be the only semantic evaluator of its own work. Routine review findings must not be handed to the human one by one; the lead agent converges the pull request autonomously within the approved `EXECUTION.md` envelope.

The human remains responsible for:

- product direction;
- material architecture decisions;
- security or privacy risk acceptance;
- unresolved P2 deferrals;
- final merge approval.

## Evidence

The pull request is the review record. Preserve, in English:

- Claude reviewer identity or role and reviewed head commit;
- any optional provider reviewer identity;
- findings and their dispositions;
- replies and resolved threads;
- corrective commits and regression tests;
- final independent-review summary;
- current green gate and preview status.

Do not claim review completion when the Claude reviewer inspected an older commit, comments remain unresolved, a required re-review is pending, or the implementer merely asserts that its own work is correct.

## Provider review policy

GitHub Copilot review cannot be the primary semantic-review mechanism because it may be unavailable, quota-limited, or paid. Therefore:

- Copilot is not required for merge readiness;
- lack of Copilot quota is never a blocker;
- Copilot review is requested only when explicitly authorized in `EXECUTION.md`;
- quota, premium-request use, and cost policy are recorded in `EXECUTION.md` before it is enabled;
- provider review never replaces the mandatory Claude reviewer;
- provider suggestions are independently validated before any change is made;
- automatic Copilot rules are never included in the default GitHub ruleset.
