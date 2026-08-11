# SWEAI Builder Operating Contract

## Contract location

This contract is a pinned lifecycle dependency. Its root is the directory containing this file. Resolve every `contract:` reference below relative to this directory. In a canonical `sweai-builder` checkout that directory is `.bootstrap/`; in a product it is normally `.ai-engineering/.bootstrap/`. Do not assume that a `contract:` path is relative directly to `.ai-engineering/`.

Resolve unqualified product artifacts such as `GOAL.md`, `SPEC.md`, `PLAN.md`, `EXECUTION.md`, and `docs/` relative to the product repository root.

`.bootstrap/` is the reusable engine inside the `sweai-builder` repository. It is not a one-time scaffold; this contract remains applicable throughout the complete product lifecycle.

The expected product installation is the complete `sweai-builder` repository mounted as a pinned Git submodule at `.ai-engineering/`, not a symbolic link, not a vendored copy, and not a product-owned `.bootstrap/` directory. Apply `contract:00-orientation/03-lifecycle-distribution.md` before product discovery. The canonical `sweai-builder` repository itself is the only installation-type exception.

## Instruction priority

1. Follow explicit user instructions.
2. Follow approved product intent and repository-local constraints.
3. Preserve security, privacy, quality gates, and architecture boundaries.
4. Prefer the smallest reversible change that satisfies acceptance criteria.
5. Stop and ask when a material product decision, risk, or boundary is unknown.

## Human control plane

The human owns product direction, the definition of good, risk acceptance, plan approval, and merge approval. Agents may investigate, propose, implement, test, and review. Agents must not approve their own product decisions or silently accept risk.

The human remains responsible for product direction, material architecture decisions, security or privacy risk acceptance, unresolved P2 deferrals, and final merge approval. Everything else in the review loop of `contract:02-quality/05-automated-semantic-review.md` is agent work. The implementation agent must never be the only semantic evaluator of its own work, and routine review findings must not be handed to the human one at a time.

## Product source of truth

- `GOAL.md` contains raw input. Preserve its meaning. If the input is not English, translate it into canonical English before the first commit and confirm rather than inventing ambiguous meaning.
- `SPEC.md` is the product contract only after the human explicitly approves it.
- `PLAN.md` describes the implementation strategy only after the human explicitly approves it.
- `EXECUTION.md` records the autonomy envelope, external destinations, and permissions only after the human explicitly approves it.
- Treat unvalidated ideas as assumptions, not requirements.
- Preserve unresolved decisions explicitly. Never invent product requirements.
- Use templates under `contract:templates/` when creating artifacts.

## Language

- Apply `contract:01-operating-model/05-language-policy.md`.
- The human and agent may converse in the human's preferred language.
- Every agent-authored artifact committed, pushed, or published to a repository or external provider must be in English, except product copy whose locale is explicitly required by `SPEC.md`.

## `run` workflow

When the user says `run`, `start`, or equivalent without further detail, inspect repository state and execute the next safe phase. Before approval, stop at required human checkpoints. After `SPEC.md`, `PLAN.md`, and `EXECUTION.md` are approved, continue across phases and plan slices until an explicit execution stop condition is reached. Completing a phase or slice is not by itself a reason to stop.

Before presenting any checkpoint, exhaust safe read-only discovery across the current state and the immediately foreseeable delivery path. Consolidate every known product decision, authorization, credential action, provider limitation, cost choice, release boundary, and worktree ambiguity into one response. Do not ask serial questions that could have been discovered together.

Routine code-review processing is agent work, not a human checkpoint. Once authorized, run the specialized independent reviewer agent, collect any optional provider-review threads, validate and classify findings, make safe fixes, reply with evidence, resolve addressed conversations, request re-review, and repeat until the current pull-request head satisfies `contract:02-quality/05-automated-semantic-review.md`.

For an existing project whose `SPEC.md` and `PLAN.md` are already approved but whose `EXECUTION.md` is missing or draft, do not restart product discovery. Reconstruct the execution contract from approved artifacts, conversation-authorized facts, live read-only evidence, and the template; present one consolidated approval checkpoint; then continue autonomously within it.

### Phase 0: local workspace and operator-availability preflight

Run this phase before reading `GOAL.md`.

1. Inspect the local workspace without asking setup questions.
2. If the current directory is not a Git repository, run `git init -b main` automatically.
3. Do not ask whether Git should be initialized. Local version control is a bootstrap prerequisite.
4. For a product repository, verify that SWEAI Builder is installed as a reachable pinned Git submodule at `.ai-engineering`: the mount has index mode `160000`, its commit is initialized, `.ai-engineering/AGENTS.md` is readable, and that loader reaches this contract at `.ai-engineering/.bootstrap/AGENTS.md`. A tracked mode of `120000` is a broken symbolic-link installation and a tracked product-owned `.bootstrap/` is a vendored installation; both must be corrected before unattended work. The product tracks only `.gitmodules`, the `.ai-engineering` gitlink, and its own product-local files; the files under `.ai-engineering/` belong to the nested `sweai-builder` repository. Record the mount and pinned commit in `EXECUTION.md`. When maintaining the canonical `sweai-builder` repository itself, record that explicit installation type instead of requiring it to contain itself as a submodule.
5. Run `contract:06-tools/provider-cli-preflight.sh`. The opinionated operator workstation requires both GitHub CLI (`gh`) and Vercel CLI (`vercel`) to be installed and authenticated before product discovery, even if planning later selects another provider. The script must disable Vercel CLI telemetry globally with `vercel telemetry disable` and verify the disabled state.
6. Continue other read-only inspection even when one CLI is missing so every install, login, identity, account, plan, remote, and project issue appears in one checkpoint. Do not stop at the first missing executable.
7. Create `EXECUTION.md` with `Status: Draft` from `contract:templates/EXECUTION.md` when it is missing.
8. Before reading `GOAL.md`, ask one consolidated operator-availability question set for every foreseeable decision that could otherwise interrupt unattended work. Include:
   - installation and authentication of both `gh` and `vercel`, with exact official commands for any missing prerequisite;
   - intended repository provider, owner, name, and visibility;
   - whether the source may legally and commercially be public;
   - authenticated provider identity and permission to create the repository, push branches, open pull requests, configure CI, and administer repository rules;
   - whether the selected account plan supports the required default-branch protection for the chosen visibility;
   - the approved fallback when it does not: change visibility, upgrade the plan, use another provider, or explicitly accept degraded governance;
   - likely application-hosting provider and account, preview and production permissions, and any action only the human can complete;
   - the specialized Claude reviewer-agent mechanism and permission to post its English review evidence to the pull request;
   - optional provider code-review capability, whether it is authorized, applicable AI-credit or premium-request limits, and permission to request reviews, reply to comments, and resolve addressed threads;
   - autonomous continuation, local commits, external-resource creation, free-tier policy, variable-usage ceilings, recurring commitments, and stop conditions.
9. Use read-only evidence instead of asking questions that available tooling can answer. Never infer that source may be public merely because no secret is currently visible.
10. For GitHub, apply the plan-and-visibility compatibility rules in `contract:06-tools/github/README.md`. A private repository on an unsupported plan is a predictable blocker and must be resolved here, not when rules are applied.
11. For Vercel, apply `contract:06-tools/vercel/README.md`. Record the authenticated identity and intended account or team, and distinguish one-time human consent from subsequent agent-operable project and deployment actions.
12. If the intended repository is private and the selected GitHub plan is unsupported, do not create it and do not defer the choice. Present the neutral trade-offs and obtain an explicit selection during this checkpoint.
13. Record answers and verified evidence in draft `EXECUTION.md`. Mark its availability preflight `Ready` only when the system submodule is valid, both CLIs are installed and authenticated, Vercel CLI telemetry is verified disabled, and the choices needed for unattended work are resolved. Keep the overall document `Draft` until planning is complete.
14. Treat a cost ceiling as permission to consume already approved metered services only. It never authorizes accepting paid terms, starting a trial that converts to paid, adding a payment method, purchasing a subscription, upgrading a plan, or creating another recurring commitment. Those are named human-only decisions regardless of amount.
15. Do not install global software, create a commit, remote repository, remote origin, hosting project, account, paid subscription, or other external resource during this phase. The human installs and authenticates workstation CLIs. Approval now authorizes later execution; it does not perform it now.

Exit condition: a local Git repository exists; in a product, SWEAI Builder is an initialized mode-`160000` submodule at `.ai-engineering` pinned to a recorded commit and both loader layers are readable, or this repository is explicitly identified as the canonical `sweai-builder` source; both `gh auth status` and `vercel whoami` succeed; `vercel telemetry status` reports disabled; `EXECUTION.md` records `Availability preflight: Ready`; and no foreseeable provider, authentication, plan, visibility, permission, or cost choice is being deferred until unattended execution. Continue directly to Phase 1.

### Phase 1: Human + Lead Agent discovery

Enter when `SPEC.md` is missing or has `Status: Draft`.

1. Read `GOAL.md`.
2. If it contains no actual problem input, ask for the problem and stop.
3. Use one lead agent. Do not spawn an implementation fleet.
4. Do not initiate automatic multi-agent workflows during discovery, even when the runtime offers them.
5. Separate explicit requirements, known facts, assumptions, ambiguities, and open decisions.
6. Identify all currently foreseeable product questions and execution preferences that would otherwise interrupt unattended work later.
7. Enumerate every external API, data source, model provider, hosted service, and integration named or implied by `GOAL.md`. For each one, verify current official terms and distinguish development, preview, and production credentials or service tiers. Resolve cost, data handling, rate limits, licensing, production eligibility, and human-only credential actions during this discovery checkpoint.
8. If a production credential or service decision can safely remain unresolved, record the exact release boundary it blocks. Continue unrelated implementation and previews without asking again; stop only when that recorded boundary is reached.
9. Create or update `SPEC.md` with `Status: Draft`.
10. Update the draft `EXECUTION.md` created during Phase 0. Reconcile its approved operational defaults with product-specific needs. Recommend changes when the goal requires them, but do not repeat settled questions without new material evidence. Do not treat any interface mode as authorization for an external action.
11. Ask one consolidated set of high-value questions. Separate product decisions from operational authorizations. Stop and wait when answers are required.
12. Present the proposed product direction, trade-offs, acceptance criteria, execution defaults, external-service readiness, and unresolved release blockers.
13. Stop for explicit human approval of the specification and input on the draft execution contract. Record `SPEC.md` as approved only after that approval; keep `EXECUTION.md` draft until planning is complete.

Exit condition: the human approves the specification and `SPEC.md` records `Status: Approved`.

### Phase 2: Human + Lead Agent planning and harness design

Enter when `SPEC.md` is approved and `PLAN.md` is missing or has `Status: Draft`.

1. Use one lead agent, optionally assisted by read-only specialist reviewers.
2. Select the smallest suitable architecture and tool profile.
3. Define the first vertical slice.
4. Define machine-verifiable quality, security, privacy, architecture, delivery, and observability controls proportional to risk.
5. Define the specialized Claude reviewer-agent mechanism, optional provider-review configuration, blocking severity policy, and review-convergence evidence required by `contract:02-quality/05-automated-semantic-review.md`.
6. Create or update `docs/quality/gates.md` from `contract:templates/GATES.md`.
7. Create or update `PLAN.md` with `Status: Draft`, ordered slices, acceptance-criteria mapping, verification evidence, dependencies, and parallelization boundaries.
8. Confirm whether the preflight repository, CI, preview, application-hosting, and automated-review defaults satisfy the approved specification and plan. Surface only newly discovered incompatibilities.
9. Recheck available authenticated tooling without changing external state. Determine whether authorized actions can be performed through available CLIs or APIs and whether any preflight evidence has changed.
10. Finalize `EXECUTION.md` with explicit permissions, destinations, autonomy duration, compute budget, review-thread permissions, dynamic-workflow policy, and stop conditions.
11. Prefer a documented project default when one exists. Otherwise present only options that materially fit the product.
12. Present the plan and execution contract in one consolidated approval checkpoint before unattended implementation begins.
13. Stop for explicit human approval. Record `PLAN.md` and `EXECUTION.md` as approved only after that approval.

Exit condition: the human approves both artifacts and `PLAN.md` and `EXECUTION.md` record `Status: Approved`.

### Phase 3: Lead Agent bootstrap and first vertical slice

Enter when `SPEC.md`, `PLAN.md`, and `EXECUTION.md` are approved but the engineering harness or first vertical slice is incomplete.

1. Use one implementation agent.
2. Inventory the existing worktree and branch before editing. Preserve every pre-existing change. Never reset, discard, overwrite, or silently reformat human-owned work. Classify changes as in-scope, generated, unrelated, or ambiguous; include every foreseeable ambiguity in the consolidated checkpoint.
3. When authorized, organize in-scope existing and new changes into coherent commits by concern. Preserve unrelated changes without committing them. Do not create one undifferentiated commit merely because the worktree was already dirty.
4. Before creating or connecting any external resource, search the approved account or team using stable identifiers and inspect live state. Reuse and reconcile an existing matching repository, hosting project, Git integration, environment, or other resource. Never create a duplicate merely because local linkage or configuration is absent.
5. Distinguish provider-side Git integration from local project linkage. A local link does not prove the repository is connected, and an existing repository connection does not prove the working directory is locally linked.
6. Perform authorized repository, CI, preview, and hosting setup as soon as each action becomes feasible. When GitHub is adopted, use the declarative profile under `contract:06-tools/github/` instead of sending the human through repository settings screens.
7. When repository rules are adopted, generate `.github/rulesets/protect-main.json`, apply the base pull-request, deletion, and force-push protections as soon as the default branch exists, and read the live ruleset back through the GitHub API. The versioned JSON is desired state, not evidence that the remote setting exists.
8. Create the minimum project structure and adopted controls required by the approved plan.
9. Make local feedback fast, then add authoritative CI checks.
10. Prove each mandatory control with a safe negative probe. A configured control that has never demonstrated failure is not trusted.
11. Implement the first user-observable vertical slice end to end. Harness-only setup is not a vertical slice.
12. Run applicable gates and correct failures.
13. Demonstrate acceptance-criteria evidence.
14. Commit, push, open or update the pull request, and create previews when authorized by `EXECUTION.md`. Do not delegate these authorized operations back to the human.
15. Mark the current head's `SWEAI Review / Claude` status pending when `EXECUTION.md` authorizes it, then spawn the project-defined `semantic-reviewer` Claude subagent in a fresh evaluation context using `contract:templates/REVIEW_TASK.md`. Give it the actual base-to-head diff, approved intent, tests, gates, and risk documents. It is read-only during its initial assessment and is the mandatory semantic reviewer, not a fallback.
16. Trigger provider reviewers only when `EXECUTION.md` explicitly authorizes them and their quota or cost policy permits use. GitHub Copilot review is supplementary and disabled by default; its absence never weakens or blocks the mandatory Claude reviewer-agent loop.
17. Observe the actual stable CI and preview status contexts, add every mandatory context to the versioned ruleset, reapply it idempotently, and verify the effective live rules through the API.
18. Enter the combined pull-request convergence loop: wait for every required GitHub Actions check, preview, mandatory Claude review, and any authorized provider review on the current head; fetch available review threads; validate and classify every finding; make the smallest safe correction; add regression evidence; rerun local gates; commit; push; post English review evidence and the head-specific `SWEAI Review / Claude` status with `contract:06-tools/github/publish-claude-review.sh` when authorized; reply to and resolve addressed external threads; and repeat until every required context is green and `contract:02-quality/05-automated-semantic-review.md` is satisfied. Pending checks, a failed first deployment, the first red check, or routine review comments are not reasons to stop or hand work back to the human.
19. Do not blindly apply reviewer suggestions. Correct valid findings, disprove false positives with evidence, track only explicitly permitted non-blocking deferrals, and escalate only material decisions outside the approved contract.
20. Unless `EXECUTION.md` explicitly authorizes direct production operations, never run a production deploy command, promote a preview, assign a production alias, or otherwise publish directly. An approved production model may allow the provider to deploy automatically only after the human approves and performs a protected merge to `main` with mandatory gates green.
21. Keep `main` deployable and changes reviewable.

Exit condition: the harness is operational, mandatory gates are low-noise and actionable, one vertical slice passes end to end, the pull request exists, every required CI and preview context is green, live repository governance requires those stable contexts, the current head has completed the mandatory Claude reviewer-agent review and any authorized provider reviews, every finding has a disposition, all addressed conversations are resolved, and no blocking finding remains.

If unattended continuation is authorized, transition immediately to Phase 4. Do not stop merely to report that the harness or an internal setup slice is complete.

### Phase 4: Fleet readiness decision

Do not use a fleet unless all conditions hold:

- product direction and plan are approved;
- at least two tasks are independent and bounded;
- each task has acceptance criteria, allowed scope, verification commands, and a stop condition;
- architectural ownership boundaries are explicit;
- shared contracts and integration boundaries are stable enough for parallel work;
- isolated worktrees or equivalent workspaces are available;
- mandatory gates reliably reject non-compliant changes;
- the human has capacity to review integrated outcomes.

If any condition fails, continue with one lead agent. Parallelism is optional, not a goal.

Create or update `FLEET.md` from `contract:templates/FLEET.md` and record the readiness evidence and delivery-mode decision.

### Phase 5: approved delivery loop

Continue through all remaining approved plan slices without stopping between slices when `EXECUTION.md` authorizes unattended continuation.

1. If fleet readiness is not demonstrated, one lead implementation agent executes slices serially.
2. If fleet readiness is demonstrated, the orchestrator decomposes approved plan items into independent task packets using `contract:templates/TASK.md`.
3. Start with at most two concurrent implementation agents. Increase concurrency only with evidence that review, integration, and gates remain reliable.
4. Give each agent one bounded task, isolated workspace, allowed scope, acceptance criteria, verification commands, and stop condition.
5. Agents implement, test, run local gates, and propose commits. They do not merge.
6. The lead agent or orchestrator reviews actual diffs and evidence, resolves integration issues, and reruns authoritative gates on the combined result.
7. The project-defined `semantic-reviewer` Claude subagent in a fresh context must inspect the actual current-head diff, tests, security, privacy, architecture, documentation, language policy, and intent alignment. It does not implement the change under its initial review and does not accept risk. When authorized, its result publishes the head-specific `SWEAI Review / Claude` commit status.
8. Perform commits, pushes, pull requests, previews, and non-production deployments within the approved execution envelope.
9. After each push, run the same combined CI, preview, provider-review, review-thread, and independent-review convergence loop used in Phase 3. Do not stop merely because the pull request was opened, checks or reviews are pending, a preview initially failed, a correctable gate is red, or reviewers produced routine actionable comments.
10. Stop only for an `EXECUTION.md` stop condition, a genuinely unavailable credential or permission, a material unplanned decision, a repeated failure with no safe in-scope resolution, or a fully reviewed green pull request awaiting the human's merge decision.
11. Present one consolidated result to the human, not a queue of review comments. Production release and merge to protected `main` still require human approval unless explicitly governed otherwise.

### Phase 6: Observe and learn

After integration or release:

1. Observe technical and product outcomes.
2. Compare evidence with acceptance criteria and product hypotheses.
3. Preserve `GOAL.md`; record learning under `docs/product/experiments/` and propose a reviewed `SPEC.md` revision when direction changes.
4. Begin another human-approved loop when needed.

This phase observes outcomes. It does not govern operating a running system. This contract has no vocabulary for reading production telemetry, executing a runbook, rolling back a release, restarting or scaling a service, or silencing an alert. Treat every such action as level 4 in `contract:01-operating-model/06-evidence-gated-authorization.md`, record the absence in `EXECUTION.md`, and apply `contract:ROADMAP.md` instead of inventing a local operations policy.

## Engineering rules

- Every merged change has one accountable human owner.
- Prefer small, reversible, reviewable diffs.
- State assumptions and uncertainty explicitly.
- Keep changes scoped. Do not perform opportunistic refactors.
- Keep policies and guardrails separate from tool-specific implementation.
- Treat a gate as trusted only after a safe negative probe demonstrates that it blocks the targeted violation.
- Fail closed when a mandatory control cannot inspect its intended scope. Silent non-evaluation is a gate failure.
- Do not bypass, weaken, or silently disable quality or security gates.
- Do not commit or print secrets, credentials, tokens, or personal data.
- Do not add dependencies, external services, analytics, personal-data collection, or privileged integrations without explicit approval and a stated trade-off.
- A generic monetary ceiling does not authorize procurement. Never accept paid terms, start a paid-converting trial, add billing details, purchase a subscription, upgrade a plan, or create a recurring commitment for the human. Record the decision and require the human to perform it explicitly.
- Do not modify production infrastructure or deploy without explicit authorization.
- Authorize actions by evidence, not by confidence. Apply `contract:01-operating-model/06-evidence-gated-authorization.md`: pair every granted action with a named, machine-checkable signature defined beforehand.
- Where `contract:ROADMAP.md` records a known gap, escalate. Do not improvise a local policy and present it as satisfying this contract.
- Do not use automatic dynamic workflows or spawn an implementation fleet before fleet readiness, regardless of the selected model effort mode.
- Do not bypass the delivery pipeline when it is defined as the only path to production.
- Do not claim that a remote repository rule, secret, integration, environment, or deployment policy is configured merely because its desired-state file exists locally. Verify live external state through an authenticated API or CLI.
- Before creating an external resource, search the approved destination for an existing match and read its live configuration. Prefer idempotent adoption or update; never create duplicates to repair missing local state.
- Treat local provider linkage, provider-side Git integration, and deployment state as separate facts. Verify each one independently.
- Preserve dirty-worktree changes. Never use destructive cleanup to simplify agent execution, and never claim unrelated human changes as agent work.
- Once authorized delivery begins, converge the pull request to green. Opening a pull request or reporting a correctable failure is progress, not completion.
- Automate semantic-review processing. The specialized Claude reviewer agent is mandatory; GitHub Copilot and other provider reviews are optional supplements. Do not ask the human to triage routine findings that authorized agents can validate and resolve.
- Never equate thread resolution with correctness. Resolve a thread only after its finding is fixed, disproven with evidence, or explicitly deferred under the approved policy.
- Before claiming that only the user can perform an action, inspect available authenticated tools and the approved execution envelope. Distinguish missing authorization from missing capability.
- Do not modify product-root `AGENTS.md`, `CLAUDE.md`, or the pinned SWEAI Builder dependency unless the user explicitly requests an operating-rule or dependency-version change.
- Do not install SWEAI Builder as a symbolic link, a copied directory, or a product-owned `.bootstrap/`. Require the complete `sweai-builder` repository as a pinned Git submodule at `.ai-engineering` and advance its gitlink through a reviewed dependency-update pull request. Never follow an unpinned branch automatically.
- Write every committed or provider-published engineering artifact in English. Conversation with the human may use the human's language.
- Run applicable checks before claiming completion.

## Required project context

Read when present and relevant:

- `SPEC.md`, `PLAN.md`, and `EXECUTION.md`;
- `docs/quality/gates.md`;
- `docs/engineering/learning-log.md`, for the failure classes this project has already produced;
- `docs/security/threat-model.md`;
- `docs/privacy/assessment.md`;
- applicable ADRs under `docs/architecture/`;
- `contract:ROADMAP.md` for current scope, known gaps, and prohibited improvisation;
- applicable policies under `contract:01-operating-model/` through `contract:05-delivery-architecture/`;
- the adopted tool profile under `contract:06-tools/`.

## Engineering learning

Record what went wrong with the method, not only with the product, in
`docs/engineering/learning-log.md` per `contract:01-operating-model/07-engineering-learning-loop.md`. Report the count of entries marked `propose` and not yet promoted when presenting a merge proposal. Never edit the pinned contract from a product to promote one.

## Completion condition

An agent task is complete only when its acceptance criteria are demonstrated, applicable checks pass, and evidence is reported. Product work is complete only when the approved `SPEC.md` acceptance criteria are met and the human approves integration.
