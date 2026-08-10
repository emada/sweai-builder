# Continuous delivery

Target flow:

```text
intent → small task → plan → implementation → verification → review → approval → main → deploy → observation
```

## Rules

- Keep `main` protected, short-lived, and deployable.
- Keep changes small and reversible.
- Pull requests, or equivalent, include test and check evidence.
- Create previews when UI or user behaviour is relevant.
- Treat configuration and infrastructure as code where applicable.
- Never expose secrets in the repository or CI logs.
- Every deployment has a risk-proportionate remediation or rollback path.
- Make the protected pipeline the only production deployment path when the risk model requires it.
- Require all authoritative merge gates before production deployment.
- Deploy incomplete or unvalidated features dark behind flags when progressive delivery is adopted.
- Keep deployment and release independently controllable.
- Version repository-governance intent when supported, apply it through authorized automation, and verify the live provider state.
- Discover external resources before creating them. Reuse matching repositories, hosting projects, Git integrations, and environments idempotently instead of creating duplicates from missing local state.
- Separate preview authorization from production authorization. Default to provider-driven production only after a human-approved protected merge with mandatory gates green; direct agent deploys and promotions require separate explicit authorization.
- Treat pull-request creation as the start of remote convergence, not task completion. Observe all required CI and preview checks, diagnose failures, push safe corrections, and repeat until green or genuinely blocked.
- Treat semantic review the same way: run the specialized Claude reviewer automatically, fetch any optional provider threads, validate every finding, fix or justify it, resolve addressed conversations, and re-review every new head until no blocking finding remains.
- Require a specialized Claude review in a fresh context of the actual current-head diff before presenting the merge decision. The implementer may not be the only semantic evaluator of its own change.
- Inventory and preserve dirty-worktree changes before implementation. Commit authorized in-scope work by coherent concern; leave unrelated human work untouched.
- Let agents create branches, pushes, and pull requests when the execution contract authorizes those operations. Do not turn routine delivery mechanics into avoidable human blockers.
