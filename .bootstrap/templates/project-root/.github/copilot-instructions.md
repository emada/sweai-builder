# Repository review instructions

Provider review in this repository is supplementary. The mandatory semantic reviewer is the specialized Claude reviewer defined at `.claude/agents/semantic-reviewer.md`; these instructions do not replace it.

When reviewing a pull request, inspect the actual diff and repository evidence. Do not rely only on the pull-request description or implementer summary.

Read and apply, when present:

- `AGENTS.md` and the operating contract it loads;
- `SPEC.md` for approved intent, acceptance criteria, non-goals, and constraints;
- `PLAN.md` for approved implementation and delivery boundaries;
- `docs/quality/gates.md` for claimed controls and commands;
- `docs/security/threat-model.md` and `docs/privacy/assessment.md` for risk controls;
- applicable architecture decisions under `docs/architecture/`.

Review for:

- incorrect or incomplete acceptance-criteria implementation;
- edge cases, error handling, state transitions, and unsafe assumptions;
- tests that pass without asserting meaningful behaviour;
- mismatches between documentation, comments, scripts, CI, and actual behaviour;
- broken paths, missing generated or referenced files, and stale instructions;
- security, privacy, GDPR, secret, dependency, and data-flow risks;
- architecture-boundary violations, unnecessary coupling, cycles, duplication, and complexity;
- accessibility, performance, observability, and deployment regressions when applicable;
- non-English engineering artifacts or provider-facing text, except localized product copy required by `SPEC.md`;
- an `.ai-engineering` entry that is not a reachable Git submodule in mode `160000`, a product-owned `.bootstrap/` directory, or product-tracked files inside `.ai-engineering/`.

Prefer concrete, actionable findings. For every finding, explain the failure scenario and identify the smallest safe correction. Label severity consistently:

- `P0 Critical`: exploitable security/privacy failure, data loss, destructive behaviour, or fundamentally wrong outcome;
- `P1 High`: likely correctness, security, privacy, architecture, or acceptance-criteria failure;
- `P2 Medium`: material maintainability, verification, operability, accessibility, or documentation defect;
- `P3 Low`: minor clarity, consistency, or optional improvement.

Do not request unrelated refactors or stylistic changes already governed by formatters and linters.
