# Project adoption checklist

## Project initialization

- [ ] Add the canonical `sweai-builder` repository as a pinned Git submodule at `.ai-engineering/`.
- [ ] Verify `git ls-files --stage .ai-engineering` reports mode `160000`, not symbolic-link mode `120000`.
- [ ] Commit `.gitmodules` and the `.ai-engineering` gitlink; confirm `git ls-files .ai-engineering/` reports no product-tracked files.
- [ ] Configure clones and CI to initialize submodules recursively.
- [ ] Create root `AGENTS.md` that initializes `.ai-engineering` recursively and loads `.ai-engineering/AGENTS.md`.
- [ ] Verify the source loader reaches the operating contract at `.ai-engineering/.bootstrap/AGENTS.md`.
- [ ] Create root `CLAUDE.md` containing `@AGENTS.md` when Claude Code is used.
- [ ] Create root `GOAL.md` containing only the original input placeholder.
- [ ] Confirm no `.bootstrap/` directory or symlink is tracked in the product repository.
- [ ] Paste the original problem statement, customer request, or discovery notes into `GOAL.md`.
- [ ] Do not create `SPEC.md`, `PLAN.md`, or `EXECUTION.md` before the workflow produces them.
- [ ] If `GOAL.md` begins in another language, create its canonical English form before the first commit without inventing requirements.

## Automatic preflight

- [ ] Initialize local Git with `git init -b main` when `.git` is absent.
- [ ] Do not ask the user whether to initialize local Git.
- [ ] Before reading `GOAL.md`, create draft `EXECUTION.md` and run one consolidated operator-availability checkpoint.
- [ ] Run `.ai-engineering/.bootstrap/06-tools/provider-cli-preflight.sh`.
- [ ] Require the human to install GitHub CLI and Vercel CLI when absent; do not install global workstation tools silently.
- [ ] Verify `gh --version`, `gh auth status`, `vercel --version`, and `vercel whoami` before product discovery.
- [ ] Run `vercel telemetry disable` and verify `vercel telemetry status` reports disabled before product discovery.
- [ ] Inspect installed CLIs, authenticated identities, existing remotes, and provider plans through read-only commands where possible.
- [ ] Record repository provider, owner, name, visibility, and whether the source may be public.
- [ ] Verify that the intended provider plan supports required default-branch governance for the selected visibility.
- [ ] If governance is unsupported, obtain an explicit early choice: public visibility, paid plan, another provider, or accepted degraded governance.
- [ ] Record repository, CI, pull-request, hosting, preview, production, cost, and unattended-execution permissions.
- [ ] Separate free-tier policy, metered usage ceilings, and recurring financial commitments; never let one generic ceiling authorize all three.
- [ ] Record that subscriptions, plan upgrades, paid-converting trials, billing actions, supporter memberships, and recurring commitments remain explicit human actions.
- [ ] Do not create an initial commit, remote, or hosting resource during preflight.
- [ ] Do not purchase a plan, create a remote, or change external state during preflight.
- [ ] Mark `Availability preflight: Ready` only when no foreseeable operational blocker is deferred until unattended work.

## Before planning

- [ ] One lead agent, not a fleet, assisted product discovery.
- [ ] `SPEC.md` exists, is materially complete, and records human approval.
- [ ] Separate assumptions and ambiguity from explicit requirements.
- [ ] Define observable acceptance criteria.

## Before writing the first code

- [ ] `PLAN.md` records human approval.
- [ ] `EXECUTION.md` records human approval.
- [ ] Repository host, CI, preview hosting, and deployment requirements are resolved or explicitly marked unnecessary.
- [ ] Existing remote repositories, hosting projects, and Git integrations were searched by stable identity before creation was authorized.
- [ ] Local hosting linkage and provider-side Git integration are recorded and verified separately.
- [ ] `.vercel/` is ignored and local Vercel linkage metadata is not committed.
- [ ] Permissions for commits, branches, pushes, pull requests, previews, and external-resource creation are recorded.
- [ ] Permission to create or update GitHub repository rulesets is recorded when GitHub is adopted.
- [ ] `gh auth status` succeeds for the intended GitHub identity before unattended delivery begins.
- [ ] `vercel whoami` succeeds for the intended Vercel identity before unattended delivery begins.
- [ ] GitHub plan and repository visibility are a supported combination, or degraded governance has explicit human risk acceptance.
- [ ] Unattended continuation and stop conditions are explicit.
- [ ] Permission to preserve, organize, and commit pre-existing in-scope worktree changes is explicit; unrelated changes remain untouched.
- [ ] The execution contract authorizes or rejects autonomous CI and preview convergence explicitly.
- [ ] The execution contract authorizes the specialized Claude reviewer agent, English review-summary publication, optional provider review, review-thread replies/resolution, and autonomous review convergence explicitly.
- [ ] `.claude/agents/semantic-reviewer.md` is present and restricts the initial review to a fresh, read-only evaluation role.
- [ ] The execution contract authorizes or rejects publication of the head-specific `SWEAI Review / Claude` status.
- [ ] Bound the first vertical slice.
- [ ] Make an explicit decision about personal data, analytics, and external services.
- [ ] For every external service, verify official development/preview and production eligibility, terms, limits, cost, credentials, and blocking release boundary.
- [ ] Define proportional quality, security, privacy, architecture, delivery, and observability controls.
- [ ] For a compatible new web UI, adopt Tailwind CSS or record why another styling system is required.
- [ ] Create `docs/quality/gates.md` from the gate-catalog template.
- [ ] Create `docs/engineering/learning-log.md` from `contract:templates/LEARNING_LOG.md`.
- [ ] Record the AI model, reasoning effort, interface approval mode, dynamic-workflow policy, concurrency ceiling, and spend ceiling.

## Before the first merge

- [ ] Types, formatting, lint, and baseline tests work.
- [ ] Secret commits are blocked.
- [ ] CI runs reproducible checks.
- [ ] `docs/engineering/learning-log.md` has a test that derives its counts from its own tables and fails when the stated value disagrees.
- [ ] Every mandatory gate has passed a safe negative probe and a clean rerun, or a named exception with recorded human risk acceptance under `contract:02-quality/04-control-effectiveness.md`.
- [ ] Controls fail closed when parsers, resolvers, scopes, or required binaries are unavailable.
- [ ] `main` remains deployable.
- [ ] A safe way exists to preview or test the change.
- [ ] When Tailwind is adopted, a browser assertion proves its production CSS import, generation, and source detection are effective.
- [ ] Tailwind utilities use complete static class names; dynamic variants map to complete strings.
- [ ] Tailwind is not loaded from a production CDN.
- [ ] The protected pipeline is the only production path when that policy is adopted.
- [ ] Direct production deploy, preview promotion, production alias, and production-branch permissions are explicit and default to `No`.
- [ ] When production is automatic after merge, the recorded trigger is a human-approved and human-performed protected merge with mandatory gates green.
- [ ] Repository rules are stored as desired state, applied through an authenticated API or CLI, and verified against live GitHub state.
- [ ] `.github/rulesets/protect-main.json` was generated from the adopted GitHub profile rather than copied without review.
- [ ] The default branch requires pull requests and blocks deletion and force pushes.
- [ ] Stable authoritative CI and preview checks are required by the live ruleset.
- [ ] The agent observed the pull request until every required CI and preview context was green, correcting safe in-scope failures without intermediate handoff.
- [ ] A specialized Claude reviewer agent in a fresh context inspected the actual current-head diff against the approved specification and evidence.
- [ ] The Claude reviewer returned `PASS` for the current head.
- [ ] When GitHub status publication is authorized, the live ruleset requires `SWEAI Review / Claude` and the current head has that successful status.
- [ ] Provider review is enabled only when explicitly authorized and within its approved quota or cost policy.
- [ ] When Copilot review is enabled, `.github/copilot-instructions.md` is tailored and present on the base branch before relying on it.
- [ ] Every review finding has a recorded disposition; no P0, P1, or unaccepted P2 finding remains.
- [ ] Every addressed or disproven review conversation is resolved, and no review is pending on the current head.
- [ ] The human receives one consolidated merge decision rather than a queue of routine review comments.
- [ ] Every committed engineering artifact and agent-authored provider message is in English, except approved localized product copy.
- [ ] The pinned `.ai-engineering` commit is reachable and its current-head review evidence records the SWEAI Builder version used.
- [ ] Any SWEAI Builder upgrade landed as a reviewed dependency-update pull request advancing the gitlink, never as an unpinned branch.

## Before increasing autonomy

- [ ] One agent completed the first vertical slice end to end.
- [ ] The first slice is user-observable; harness-only setup does not count.
- [ ] Gates are low-noise and failures are actionable.
- [ ] The human can review agent output without creating a review queue.
- [ ] Parallel work is isolated by worktrees or equivalent.
- [ ] At least two tasks are independent and bounded.
- [ ] Shared contracts have a single coordinated owner.
- [ ] Service or workspace boundaries prevent unintended imports and state access.
- [ ] Every task has allowed scope, acceptance criteria, verification commands, and a stop condition.
- [ ] Security, privacy, and cost are considered.
- [ ] Initial fleet concurrency is capped at two agents.
- [ ] `FLEET.md` records readiness evidence and the serial-or-fleet decision.
