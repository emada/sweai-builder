# SWEAI Builder

Reusable, tool-independent operating rules for AI-assisted software delivery across the complete product lifecycle.

`sweai-builder` is the canonical, independently versioned lifecycle repository. `.bootstrap/` is its reusable engine and contains the operating contract, policies, guardrails, tool profiles, reviewer instructions, and generated-artifact templates used from discovery through operation. Bootstrap is the installation phase, not the identity of the system: the contract stays applicable for the whole lifecycle.

A consuming product installs the complete `sweai-builder` repository as a pinned Git submodule at `.ai-engineering/`. Do not copy, vendor, or symlink `.bootstrap/` into a product. The product commits `.gitmodules`, the `.ai-engineering` gitlink in Git mode `160000`, and its own product-local files, then advances that gitlink through reviewed dependency-update pull requests. See `00-orientation/03-lifecycle-distribution.md`.

`.ai-engineering/.bootstrap/` is visible in a product checkout because it belongs to the nested submodule repository. Its files are not stored as files in the parent product repository's history; the parent stores only the submodule commit pointer.

The product root contains these initial entry-point files:

- `AGENTS.md` initializes the declared submodule when needed and loads `.ai-engineering/AGENTS.md`, which resolves the operating contract at `.ai-engineering/.bootstrap/AGENTS.md`.
- `CLAUDE.md` imports the root `AGENTS.md` for Claude Code.
- `GOAL.md` contains only the original problem statement, customer request, or discovery notes.
- `.claude/agents/semantic-reviewer.md` defines the mandatory specialized Claude reviewer.

Do not create `SPEC.md` initially. The first `run` completes the operational availability checkpoint, then starts a Human + Lead Agent discovery loop and drafts the specification using `templates/SPEC.md`. Implementation begins only after explicit human approval of the specification, plan, and execution contract.

## Current scope and known gaps

SWEAI Builder is a **delivery** contract: it governs an agent that changes software, from discovery to a reviewed, green pull request awaiting human merge approval.

**It does not yet support observability and operations correctly, and does not pretend to.** The lifecycle ends at merge: there is no telemetry or alerting profile, no incident-evidence collection, and no runtime authorization vocabulary. Until that lands, every action against a running production system is a human action, and improvising a local operations policy is prohibited.

`ROADMAP.md` catalogues the known gaps, what the next versions add, and the trigger that makes each one worth building.

## Operating sequence

```text
automatic local git init
→ mandatory gh + Vercel CLI install/auth verification
→ pre-discovery operator-availability checkpoint
→ GOAL
→ Human + Lead Agent discovery
→ human-approved SPEC
→ product-specific execution reconciliation
→ human-approved PLAN + EXECUTION contract
→ one agent builds the harness and first vertical slice
→ fleet-readiness check
→ Human + Orchestrator + isolated Agent Fleet
→ machine-enforced gates
→ human merge/release approval
→ observation and product learning
```

The fleet is an execution multiplier, not a product-decision mechanism. Use it only after direction, task boundaries, and evaluation are reliable.

The `.ai-engineering` submodule must already be declared and initialized before `run`; it is how the agent can read this contract. Local product Git initialization is otherwise automatic and precedes product discovery. Before reading `GOAL.md`, the agent runs `06-tools/provider-cli-preflight.sh`, requires the human to install and authenticate both GitHub CLI and Vercel CLI if necessary, creates draft `EXECUTION.md`, and runs one consolidated operator-availability checkpoint. It resolves repository visibility, provider identity and plan, default-branch governance capability, hosting preferences, external permissions, costs, and approved fallbacks. No external resource is created at this point; the purpose is to prevent predictable questions from appearing after the human leaves.

Discovery and planning reconcile those early operational defaults with the actual product. Before unattended implementation, the human approves the final `EXECUTION.md`. The approved execution contract lets agents continue through plan slices, create authorized commits and previews, and perform authorized remote setup without waiting for the human after every step.

After reading the goal, the lead agent resolves every project-specific external API and service in the same initial discovery checkpoint. Development, preview, and production eligibility are separate decisions. An unresolved production key may block only the recorded release boundary while unrelated implementation continues.

Cost control separates free-tier use, metered consumption of already approved services, and procurement. A generic monthly ceiling never allows an agent to accept paid terms, start a paid-converting trial, add billing information, buy a subscription, upgrade a plan, or create a recurring commitment for the human.

External repository configuration follows the same policy-as-code principle as source quality. When GitHub is selected, the agent generates a versioned repository ruleset, applies it idempotently through authenticated `gh` commands, and reads live state back through the API. A local configuration file alone is not evidence that a remote control is active.

External setup is discovery-first and idempotent. Agents inspect approved accounts for existing repositories, hosting projects, Git integrations, and environments before creating anything. Local provider linkage and provider-side Git integration are verified separately; neither is evidence of the other.

Preview and production permissions are separate. The default Vercel model prohibits direct agent production commands and promotions. Production may occur automatically only after the human approves and performs a protected merge to `main` with mandatory gates green.

Checkpoints are consolidated. Before pausing, the lead agent exhausts safe read-only discovery and presents all foreseeable decisions and authorizations together. Existing projects with approved specification and plan but no execution contract receive one reconstructed `EXECUTION.md` approval checkpoint rather than restarting discovery.

After approval, delivery continues through pull-request convergence. Agents preserve the existing worktree, organize authorized in-scope changes into coherent commits, open or update the pull request, observe real CI and Vercel contexts, update and reapply repository governance, diagnose failures, and push corrections until the pull request is green.

Semantic review follows the same autonomous convergence model. A specialized Claude reviewer agent in a fresh, initially read-only context inspects the actual current-head diff. This review is mandatory and does not depend on GitHub Copilot quotas. Provider review is an optional supplementary signal enabled only by explicit authorization. The orchestrator validates every finding, fixes or disproves it with evidence, replies in English, resolves addressed external conversations, and re-runs the Claude review until the current head passes. The human receives one fully reviewed green merge proposal, not a queue of routine review comments.

The advanced workflow depends on five mechanisms:

1. human-owned product direction and risk;
2. machine-verifiable controls that are proven by negative probes;
3. contract-first boundaries and isolated workspaces for parallel tasks;
4. automated specialized Claude review, optionally supplemented by provider review, that converges every finding;
5. an orchestrator that integrates evidence and presents one consolidated human decision.

## Directory map

| Directory                  | Purpose                                                                                                |
| -------------------------- | ------------------------------------------------------------------------------------------------------ |
| `00-orientation`           | Adoption order and usage rules                                                                         |
| `01-operating-model`       | Human accountability and agent boundaries                                                              |
| `02-quality`               | Quality policy, layered gates, automated semantic review, and control-effectiveness proof              |
| `03-security-privacy`      | Security, privacy, GDPR, and supply chain policy                                                       |
| `04-product`               | Product discovery and experiments                                                                      |
| `05-delivery-architecture` | Architecture, delivery, observability, and optional parallel-agent boundaries                          |
| `06-tools`                 | Replaceable baseline, high-velocity, and provider automation profiles                                  |
| `07-project-adoption`      | Project adoption checklist and agent instructions                                                      |
| `templates`                | Structures for `SPEC.md`, `PLAN.md`, `EXECUTION.md`, task packets, and other agent-generated artifacts |
| `install-project.sh`       | Initializes a product and installs `sweai-builder` as a pinned `.ai-engineering` submodule             |
| `ROADMAP.md`               | Current scope, known gaps, next versions, and explicit non-goals                                       |

The canonical source is the separate `sweai-builder` repository. Product repositories contain only `.gitmodules`, the pinned `.ai-engineering` gitlink, and small project-root loader or provider artifacts generated from the approved templates.

## Non-negotiable separation

Files `01` through `05` define desired outcomes and constraints. They do not prescribe vendors or products. Tool selection belongs only in `06-tools`.

Do not adopt a tool because it is popular. Adopt it only when it enforces a named rule, controls a known risk, and produces actionable signal at an acceptable cost.

## Scaling rule

Start with one supervised agent and a small set of fast gates. Increase autonomy, parallelism, or gate strictness only after the human owner can reliably review, operate, and maintain the resulting system.

For a small application, use the baseline TypeScript web profile and a modular single deployable. Adopt the high-velocity monorepo profile only when the approved design genuinely benefits from contract-first workspaces, independent services, or a fleet.

For a compatible new web interface, the baseline profile adopts Tailwind CSS v4 through the framework's supported build integration. Existing design systems and incompatible browser targets require an explicit alternative rather than a forced migration.

## Provider automation

The opinionated operator workstation includes current authenticated installations of both `gh` and `vercel`. Installation and interactive authentication are one-time human actions performed before the goal is read. The preflight disables Vercel CLI telemetry globally and verifies the resulting setting as a privacy default. CLI availability does not force a project to use either provider.

Provider consent and credentials are established once by the human. Subsequent repository creation, default-branch selection, ruleset application, pushes, pull requests, checks, and previews are agent operations when `EXECUTION.md` authorizes them and authenticated tooling is available.

For GitHub, repository visibility and plan compatibility are decided before product discovery. Public repositories support rulesets on GitHub Free; private repositories require GitHub Pro, Team, or Enterprise. If that combination is unavailable, the human chooses public disclosure, a plan upgrade, another provider, or explicit degraded governance before unattended work starts. The specialized Claude reviewer is the default semantic-review mechanism. Copilot availability, automatic review, effort, and AI-credit policy are optional decisions in the same checkpoint and default to disabled. Provider review supplements rather than replaces the Claude reviewer.

English is the canonical language for every committed engineering artifact and every agent-authored message published to repository or provider systems. The human and agent may converse in another language. Product copy follows the locales approved in `SPEC.md`.

The default GitHub ruleset is named `SWEAI Builder: protect default branch` and the mandatory reviewer publishes the `SWEAI Review / Claude` commit status. Automatic Copilot review rules are never part of the default ruleset.

The GitHub implementation profile lives under `06-tools/github/`. The Vercel implementation profile lives under `06-tools/vercel/`. They deliberately avoid placing administrative credentials in repository workflows.
