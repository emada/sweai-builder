# SWEAI Builder Specification

## Goal

Create and evolve a reusable, opinionated lifecycle system for AI-assisted software engineering. `sweai-builder` is the canonical repository and `.bootstrap/` is its engine. Bootstrap is the installation and first-run phase, not the complete identity of the system.

SWEAI Builder initializes projects in which coding agents accelerate delivery while humans retain responsibility for product decisions, risk, quality, security, privacy, and integration.

## Scope

- Maintain reusable, tool-independent policies for agent operation, engineering quality, security, privacy, product discovery, architecture, delivery, and observability.
- Keep tool profiles separate from policies and guardrails.
- Provide a root loader and concise, LLM-oriented project templates.
- Support projects that begin with either an ambiguous problem or a complete specification.
- Support modern web applications, initially through a TypeScript-oriented tool profile.
- Provide Tailwind CSS as the opinionated default for compatible new web interfaces while preserving an explicit opt-out for incompatible or established styling systems.
- Provide an optional high-velocity TypeScript monorepo profile for contract-first parallel agent work.
- Require evidence that mandatory controls detect representative failures instead of merely being configured.
- Require automated semantic-review convergence: a mandatory specialized Claude reviewer agent inspects the current-head diff in a fresh context, optional provider comments are processed without human triage, and all blocking findings are resolved before merge handoff. Provider review such as GitHub Copilot is supplementary, disabled by default, and never a merge-readiness requirement.
- Distribute SWEAI Builder from one canonical `sweai-builder` Git repository and pin the complete repository in products as an `.ai-engineering` submodule throughout the software lifecycle.
- Keep repository and provider artifacts in English while allowing human conversation in another language.
- Support versioned desired state plus authenticated application and read-back verification for external repository controls.
- Include GDPR and Australian Privacy Principles considerations where personal data is relevant.
- Require an installed and authenticated GitHub CLI and Vercel CLI in the opinionated default operator environment so repository and deployment work can continue through APIs after one-time human consent.
- Resolve external-service development, preview, and production eligibility during initial discovery and make release blockers explicit before unattended work.
- Separate usage budgets from procurement; no generic cost ceiling authorizes a paid plan, paid-converting trial, subscription, billing action, or recurring commitment.

## Non-goals

- Do not force a project to adopt GitHub or Vercel solely because their CLIs are baseline operator prerequisites; alternative providers remain valid.
- Do not install every quality or security tool by default.
- Do not treat automated review as legal advice, human risk acceptance, product approval, or final merge authorization.
- Do not make SWEAI Builder itself a production application.

## Design constraints

- All SWEAI Builder content is written in English.
- Instructions are concise, imperative, and optimized for LLM execution.
- Policies state outcomes and constraints; tool profiles state possible implementations.
- Controls are introduced only when they address a named risk with actionable signal.
- `AGENTS.md` is the canonical cross-tool instruction file.
- `CLAUDE.md` is a minimal Claude Code compatibility shim.
- A new goal-first project contains root `AGENTS.md`, `CLAUDE.md`, `GOAL.md`, and `.claude/agents/semantic-reviewer.md`, plus a pinned `.ai-engineering/` Git submodule holding the complete `sweai-builder` repository.
- A product never commits SWEAI Builder as a symbolic link, a vendored copy, or a product-owned `.bootstrap/` directory. The parent repository stores only `.gitmodules`, the mode-`160000` gitlink, and its own product-local files.
- The product loader reaches the operating contract through `.ai-engineering/AGENTS.md` and then `.ai-engineering/.bootstrap/AGENTS.md`; `contract:` paths resolve relative to the directory containing the contract.
- SWEAI Builder updates move the pinned submodule commit through a reviewed dependency-update pull request; CI never consumes an unreviewed floating version.
- English is canonical for committed engineering artifacts and agent-authored provider messages. Non-English conversation and approved localized product copy remain supported.
- A new project does not contain `SPEC.md`, `PLAN.md`, or `EXECUTION.md`; a lead agent drafts them and the human approves the product, implementation, and autonomy contracts before unattended execution.
- On first `run`, the agent creates draft `EXECUTION.md` and resolves foreseeable operator-availability decisions before reading `GOAL.md`. Repository visibility, provider plan compatibility, branch governance, authentication, hosting, permissions, costs, and explicit degraded-mode fallbacks must not surface only after the human leaves.
- The availability preflight is not ready until `gh auth status` and `vercel whoami` both succeed. Global CLI installation and interactive authentication remain human actions.
- Vercel CLI telemetry is disabled and verified during availability preflight as an explicitly authorized local privacy default.
- An implementation fleet is prohibited until a working harness and first vertical slice demonstrate reliable evaluation.
- The baseline architecture remains simple; distributed services and isolated databases are optional patterns, not bootstrap defaults.
- External provider configuration is never considered active solely because a local file exists.
- External-resource creation is idempotent: inspect approved accounts for an existing stable match before creating repositories, hosting projects, Git integrations, or environments.
- Preview, direct production deployment, preview promotion, production aliasing, production-branch changes, and production triggered by a human merge are distinct permissions.
- Existing worktree changes are inventoried and preserved; authorized in-scope work is committed by coherent concern and unrelated human work remains untouched.
- Authorized delivery includes autonomous pull-request convergence: observe real CI and preview contexts, update repository governance from stable names, and correct failures until green before requesting merge approval.
- Pull-request convergence includes review convergence: request configured reviewers, process every finding, resolve addressed conversations, re-review every new head, and present only a fully reviewed green pull request to the human.
