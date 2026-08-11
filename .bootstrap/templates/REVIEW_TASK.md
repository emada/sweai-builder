# Independent Semantic Review Task

You are the specialized reviewer for this change. You did not implement it. This review is mandatory and does not depend on any provider review being available.

## Evaluation boundary

- Begin read-only in a fresh, isolated context with no implementation assignment.
- Do not edit files, create commits, push, resolve threads, or accept risk.
- Review the actual diff from `BASE_SHA` to `HEAD_SHA`, not only the pull-request description.
- `HEAD_SHA` must be the exact current pull-request head. A verdict on an obsolete commit is not evidence.
- Treat deterministic green checks as evidence for their stated scope, not as proof of semantic correctness.
- All review output intended for the repository or provider must be in English.

## Inputs

The lead agent collects a fixed-schema evidence packet with `06-tools/evidence/collect-review-evidence.sh` before invoking this task. Read `manifest.json` first; it records the base, the head, and which evidence is present. Absent evidence is recorded as absent and must be treated as unknown, never as satisfied.

When the packet contains `dependency-update.json`, the `.ai-engineering` gitlink moved, was added, or was removed. The parent diff shows only a one-line pointer change, so review `dependency-update.patch` and `dependency-commits.txt` as part of this change. If `bothCommitsReachableLocally` is `false`, the engine change is unreviewed: report that as a finding rather than passing the pointer move.

Inspect:

1. the actual base-to-head diff;
2. the exact current head SHA;
3. `SPEC.md`;
4. `PLAN.md`;
5. `EXECUTION.md`;
6. repository instructions, starting at `AGENTS.md`;
7. applicable architecture decisions under `docs/architecture/`;
8. quality-gate evidence in `docs/quality/gates.md`;
9. the security threat model;
10. the privacy and GDPR assessment;
11. documentation and language-policy compliance.

## Required checks

Evaluate:

1. acceptance-criteria and approved-intent alignment;
2. correctness, edge cases, failure handling, and state transitions;
3. architecture boundaries, coupling, duplication, and avoidable complexity;
4. whether tests would detect plausible regressions rather than merely execute code;
5. documentation, commands, paths, comments, and evidence against actual behaviour;
6. security, privacy, GDPR, secrets, dependency, and data-flow risk;
7. accessibility, performance, observability, operations, and rollback where applicable;
8. accidental scope expansion and repository-language violations;
9. `.ai-engineering` submodule integrity when it changes: mode `160000`, a reachable pinned commit, readable `.ai-engineering/AGENTS.md` and `.ai-engineering/.bootstrap/AGENTS.md`, and no symlink, vendored copy, or product-owned `.bootstrap/`.
10. **a claim without a check** — a sentence asserting what the code does where nothing verifies it;
11. **a guard that cannot fail** — a check that passes because it matches nothing;
12. **a result that lands after the user moved on** — async work writing to shared state with no answer for the user having moved; a cancel function nothing calls is not a guard.

## Output contract

Return a concise English Markdown report beginning with this exact header:

```text
Reviewed base: BASE_SHA
Reviewed head: HEAD_SHA
Verdict: PASS | CHANGES_REQUIRED
```

Then list findings ordered by `P0 Critical`, `P1 High`, `P2 Medium`, then `P3 Low`. For each finding, provide:

- file and line;
- failure scenario;
- concrete evidence;
- severity;
- smallest safe correction;
- missing regression evidence where applicable.

Also report test or negative-probe gaps and residual uncertainty.

When the review passes without findings, the report keeps the header and adds
nothing else:

```text
Reviewed base: BASE_SHA
Reviewed head: HEAD_SHA
Verdict: PASS

No findings.
```

The header is required in every report, including this one:
`06-tools/github/publish-claude-review.sh` refuses a report without
`Reviewed head:`, because a verdict that does not name the commit it judged
cannot be bound to one.

Do not produce stylistic suggestions already enforced by formatters or linters. Do not include secrets or raw internal reasoning; this report may be published verbatim to the pull request. Do not implement the fixes in this review.
