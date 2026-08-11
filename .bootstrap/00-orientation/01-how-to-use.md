# SWEAI Builder usage

## Required reading order

1. Read `01-operating-model` before delegating work to an agent.
2. Read `02-quality` before configuring a pipeline.
3. Read `03-security-privacy` before collecting data, integrating services, or granting agent tools.
4. Read `04-product` before treating a green deployment as product success.
5. Use `05-delivery-architecture` to structure the repository and delivery flow.
6. Select implementations from `06-tools` only after the required controls are defined.

## Project adoption

`sweai-builder` is the canonical lifecycle repository and `.bootstrap/` is its engine. Install the complete repository in a goal-first product as a pinned submodule with the bundled installer:

```bash
.bootstrap/install-project.sh \
  TARGET_DIRECTORY \
  SWEAI_BUILDER_REPOSITORY_URL \
  [SWEAI_BUILDER_BRANCH]
```

The branch argument defaults to `main`.

The resulting product layout is:

```text
AGENTS.md                  # loads .ai-engineering/AGENTS.md
CLAUDE.md                  # Claude Code shim: @AGENTS.md
GOAL.md                    # original problem statement only
.claude/agents/semantic-reviewer.md   # mandatory Claude reviewer definition
.gitmodules                # submodule source and configuration
.ai-engineering/           # pinned mode-160000 submodule: the sweai-builder repository
.ai-engineering/AGENTS.md  # source loader
.ai-engineering/.bootstrap/AGENTS.md  # operating contract
```

Never install `.ai-engineering/` as a filesystem symlink and never commit a product-owned `.bootstrap/` directory. `.ai-engineering/.bootstrap/` is visible only because it belongs to the nested submodule repository; the parent product stores the submodule commit pointer, not those files.

Do not create `SPEC.md`, `PLAN.md`, or `EXECUTION.md` in the copied template. Paste the original problem into `GOAL.md` and invoke `run`. The agent initializes local Git, verifies that both `gh` and `vercel` are installed and authenticated, creates a draft `EXECUTION.md`, and completes one pre-discovery operator-availability checkpoint before it reads `GOAL.md`. The human performs any missing global installation or interactive login during that checkpoint. It also resolves repository visibility, provider account and plan, branch-governance compatibility, hosting preferences, permissions, costs, and fallbacks that could otherwise interrupt unattended work. One lead agent then assists discovery and drafts the specification. Human approval is required for the specification, plan, and final execution contract before unattended implementation. The fleet is considered only after a working harness and a verified vertical slice.

As the project evolves, create and maintain:

```text
SPEC.md                       # approved product contract
PLAN.md                       # approved implementation strategy
EXECUTION.md                  # approved autonomy and external-action envelope
FLEET.md                      # serial-or-fleet readiness and integration evidence
docs/quality/gates.md         # mandatory checks and required evidence
docs/engineering/learning-log.md # how the work failed, and what guards it now
docs/security/threat-model.md # assets, threats, controls, residual risk
docs/privacy/assessment.md    # data, purpose, retention, processors
docs/architecture/            # material technical decisions
docs/product/experiments/     # hypotheses, evidence, and learning
.github/rulesets/              # versioned desired state for GitHub branch governance when adopted
```

For every SWEAI Builder rule, record one status: `adopted`, `deferred`, or `not-applicable`. Record a short rationale.

Tool-specific project-root artifacts are generated from `.ai-engineering/.bootstrap/templates/project-root/` only when the approved plan adopts the corresponding provider. Do not copy provider configuration blindly.

The root loaders are generated artifacts and belong to the product. SWEAI Builder policies and templates remain owned by the submodule repository.

Update SWEAI Builder during the product lifecycle by moving the submodule to an approved SWEAI Builder commit and reviewing the gitlink change in a dependency-update pull request. Do not float CI against an unpinned branch.

## Add a control only when

1. The controlled risk is named.
2. The expected signal is defined.
3. Execution and maintenance cost are acceptable.
4. The correct delivery layer is known.
5. An owner is responsible for resolving failures.
