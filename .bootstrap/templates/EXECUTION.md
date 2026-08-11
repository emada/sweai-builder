# [Project Name] Execution Contract

Status: Draft

Availability preflight: Pending / Ready

## SWEAI Builder dependency

- Canonical `sweai-builder` repository URL:
- Tracked branch:
- Product mount path: `.ai-engineering`
- Installation type: Pinned Git submodule / Canonical `sweai-builder` source repository
- Pinned commit:
- Submodule initialized and `.ai-engineering/AGENTS.md` readable: Yes / No
- Operating contract reachable at `.ai-engineering/.bootstrap/AGENTS.md`: Yes / No
- Git index mode is `160000` rather than symbolic-link mode `120000`: Yes / No
- Product tracks no files inside `.ai-engineering/` and owns no `.bootstrap/`: Yes / No
- CI fetches submodules recursively: Yes / No
- May advance the pinned SWEAI Builder commit through a dependency-update pull request: Yes / No
- Symbolic-link, vendored-copy, or product-owned `.bootstrap/` fallback authorized: No
- Unpinned-branch tracking authorized: No

## Pre-discovery operator availability

- GitHub CLI installed and version recorded: Yes / No
- `gh auth status` succeeds: Yes / No
- GitHub authenticated identity:
- Vercel CLI installed and version recorded: Yes / No
- Vercel CLI telemetry disabled and verified: Yes / No
- `vercel whoami` succeeds: Yes / No
- Vercel authenticated identity:
- Vercel account or team scope:
- Intended repository provider: GitHub / GitLab / Other / Local only
- Intended owner or organisation:
- Intended repository name:
- Intended visibility: Private / Public
- Source is approved for public visibility: Yes / No / Not applicable
- Provider account or organisation plan:
- Required default-branch governance supported for this visibility: Yes / No / Unknown
- Evidence source and date:
- Approved fallback if governance is unsupported: Change visibility / Upgrade plan / Different provider / Explicitly accept degraded governance / Not applicable
- Authenticated CLI identity:
- Repository administration permission expected: Yes / No / Unknown
- Likely application-hosting provider and account:
- Free-tier-only policy: Yes / No
- Variable usage ceiling for already approved services:
- New paid plans, trials that convert to paid, subscriptions, and recurring commitments authorized by a generic ceiling: No
- Human-approved recurring commitments already in place:
- Human-only consent, login, billing, or installation action required before unattended work:
- Availability blockers remaining:

Complete this section before reading `GOAL.md`. Both `gh` and `vercel` must be installed and authenticated, and Vercel CLI telemetry must be disabled. Prefer read-only CLI or API evidence over questions except for the explicitly approved local telemetry opt-out. The human performs global installation and interactive login; do not create external resources or purchase a plan during this preflight.

## Authorization model

Apply `01-operating-model/06-evidence-gated-authorization.md`. Every `Yes` below is a ceiling, not a grant: the action is permitted only while its named signature holds at the moment it runs.

| Action                      | Required signature | Enforced by                                      |
| --------------------------- | ------------------ | ------------------------------------------------ |
| Publish gate evidence       | `evidence-current` | `06-tools/evidence/generate-evidence.mjs verify` |
| Publish a review verdict    | `review-current`   | `06-tools/github/publish-claude-review.sh`       |
| Apply repository governance | `ruleset-verified` | `06-tools/github/apply-repository-ruleset.sh`    |

- Highest autonomy level authorized: 0 / 1 / 2 / 3
- New actions introduced without a named signature: None

### Runtime operations

SWEAI Builder does not yet model authorization for operating a running system. Until `ROADMAP.md` item 1 lands, the following remain level 4 and are performed by a human:

- Read production telemetry, logs, or traces: Human only
- Execute a runbook or rollback: Human only
- Restart, scale, or reconfigure a running service: Human only
- Silence, suppress, or edit an alert: Human only

Record here if this product genuinely needs operational autonomy; that need is a signal it has outgrown the current version.

## Autonomous execution

- Continue through all approved plan slices without pausing between slices: Yes / No
- Maximum unattended duration:
- Maximum agent concurrency:
- Default execution mode: One lead agent / Orchestrated fleet when ready
- Model and reasoning-effort policy:
- Interface approval mode:
- Dynamic workflows or automatic fleet orchestration allowed: Yes / No
- May create local commits: Yes / No
- May organize and commit pre-existing in-scope worktree changes: Yes / No
- Pre-existing unrelated changes disposition: Preserve uncommitted / Separate branch or commit explicitly authorized / Other
- May create branches and worktrees: Yes / No
- May push approved branches: Yes / No
- May open or update pull requests: Yes / No
- Continue through CI and preview retries until the pull request is green: Yes / No
- May update versioned required-status contexts from observed live checks and reapply repository governance: Yes / No
- Specialized Claude review required before merge handoff: Yes
- Primary semantic reviewer: Specialized Claude reviewer agent in a fresh context
- Approved Claude reviewer model and reasoning effort:
- May post or update the Claude review summary on the pull request: Yes / No
- May create or update the `SWEAI Review / Claude` commit status: Yes / No
- Optional provider review enabled: Yes / No
- May request optional provider reviewers and re-reviews: Yes / No
- May read, reply to, and resolve pull-request review threads: Yes / No
- Continue through review, repair, and re-review until no blocking finding remains: Yes / No
- May create tracked follow-ups for non-blocking review findings: Yes / No

## Repository destination

- Provider: GitHub / GitLab / Other / Local only
- Owner or organisation:
- Repository name:
- Visibility: Private / Public
- Source approved for this visibility: Yes / No
- Provider account or organisation plan:
- Default-branch protection supported for this visibility: Yes / No
- Protection capability verified by:
- Approved degraded-governance exception, if any:
- Authenticated CLI identity:
- Repository administration permission verified: Yes / No
- May create the remote repository: Yes / No
- May configure CI: Yes / No
- May create or update repository rulesets: Yes / No
- Repository ruleset desired-state file:
- May set the default branch: Yes / No
- May configure repository secrets and environments: Yes / No
- GitHub Copilot code review available for this owner and repository: Yes / No / Unknown / Not applicable
- Automatic Copilot review authorized: No / Yes / Not applicable
- Review draft pull requests: Yes / No / Not applicable
- Review every new push: Yes / No / Not applicable
- Copilot review effort: Low / Medium / Provider default / Not applicable
- Copilot review AI-credit or premium-request policy:

GitHub Copilot review is optional and defaults to `No`. A missing quota or unavailable provider review does not replace or block the mandatory specialized Claude reviewer.

## Language and publication

- Human conversation language:
- Agent response language:
- Canonical repository and provider language: English
- Non-English committed engineering artifacts authorized: No
- Approved product-localization exceptions from `SPEC.md`:
- Agent-authored branch names, commits, pull requests, issues, review comments, replies, and release notes are English: Yes / No

## Application hosting

- Required: Yes / No / Decide from approved plan
- Provider:
- Account or team:
- Project name:
- Existing project ID, if found:
- Existing project inspected live: Yes / No / Not found
- Provider-side Git repository integration verified: Yes / No / Not configured
- Local working directory linked to the existing project: Yes / No / Not required
- May create or link the hosting project: Yes / No
- May create preview deployments: Yes / No
- May run a direct production deploy command: Yes / No
- May promote a preview or assign a production alias: Yes / No
- May change the production branch: Yes / No
- Production branch:
- Production release model: Automatic only after human-approved protected merge with green gates / Human performs a separate release / Direct agent release explicitly authorized / No production release

Creating a preview, linking a local directory, and connecting a Git repository do not authorize production. Unless explicitly stated otherwise, the default is no direct agent production operation; an automatic production deployment may occur only as the consequence of a human-approved and human-performed merge to the protected production branch.

## External services and credentials

- Approved services and existing plans:
- Free-tier-only policy: Yes / No
- Variable or usage-based spending ceiling for already approved services:
- AI subscription or API spend ceiling:
- Action when 80% of a spend ceiling is reached:
- Agent may accept paid terms, start a paid-converting trial, add billing details, purchase a subscription, or upgrade a plan: No
- Named recurring commitment approved by the human, if any:
- Human action required to activate that commitment:
- Available authenticated tools:
- Credentials the user must provide:

Never write credentials or secret values into this file.

For every external service required by the specification, record release readiness:

| Service | Purpose | Development/preview access | Production access | Terms and limits verified | Cost | Human action | Blocking boundary |
| ------- | ------- | -------------------------- | ----------------- | ------------------------- | ---- | ------------ | ----------------- |
|         |         |                            |                   |                           |      |              |                   |

## Stop conditions

Stop and request the user when:

- an action exceeds an authorization above;
- a material product, architecture, privacy, security, or cost decision is not covered by the approved plan;
- a required credential or external permission is unavailable;
- a destructive or production-impacting action requires confirmation;
- an approved time, compute, token, or monetary budget would be exceeded;
- a paid plan, paid-converting trial, subscription, billing action, or recurring commitment is required and has not been performed explicitly by the human;
- mandatory gates repeatedly fail and no safe in-scope resolution remains;
- the approved plan has converged to a fully reviewed green pull request with no blocking findings or unresolved conversations and requires the human's merge or release decision.

## Approval

- Approved by:
- Approved on:
