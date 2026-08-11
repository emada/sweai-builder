# GitHub repository automation profile

Use this profile when an approved `EXECUTION.md` selects GitHub and authorizes repository administration.

## Desired state and live state

- Store the intended default-branch ruleset at `.github/rulesets/protect-main.json`.
- Generate it from `templates/project-root/.github/rulesets/protect-main.json` under the installed SWEAI Builder submodule.
- Apply it with `06-tools/github/apply-repository-ruleset.sh` under the installed SWEAI Builder submodule.
- The versioned ruleset is named `SWEAI Builder: protect default branch`; the apply script updates that named ruleset instead of creating duplicates.
- Verify the live ruleset through the GitHub API after every apply.
- Never treat a committed JSON file as proof that GitHub is configured.

GitHub does not automatically apply a ruleset merely because its JSON is committed. The file is reviewable desired state; `gh api` is the application mechanism.

## Prerequisites

- `gh` is installed.
- `gh auth status` succeeds for the intended host and account.
- The authenticated identity has repository Administration permission with write access.
- The target repository exists and has a default branch.
- `EXECUTION.md` authorizes repository-ruleset changes.

If authentication or authorization is missing, report it during the consolidated pre-implementation checkpoint. Do not discover a predictable credential blocker after unattended work begins.

## Mandatory pre-discovery decision

Resolve repository visibility and protection capability during Phase 0, before reading `GOAL.md` and before creating the remote repository.

Use read-only provider evidence when available:

```bash
gh auth status
gh api user --jq '{login, type, plan: .plan.name}'
```

For an organisation-owned repository, inspect the intended organisation and its plan through the GitHub API when the authenticated identity may view it. If the API omits plan information, mark capability `Unknown` and ask the human; do not assume support.

Apply this compatibility matrix:

| Repository visibility | GitHub plan                     | Branch rulesets and protected branches |
| --------------------- | ------------------------------- | -------------------------------------- |
| Public                | GitHub Free or higher           | Supported                              |
| Private               | GitHub Pro, Team, or Enterprise | Supported                              |
| Private               | GitHub Free                     | Not supported                          |

Treat this as a baseline, not permanent truth. Verify current availability against [GitHub's ruleset documentation](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets) during preflight when network access is available.

When the intended combination is unsupported, ask the human to choose before unattended work begins:

1. make the repository public, only after explicit source-disclosure approval;
2. upgrade to a supporting GitHub plan;
3. use another provider that supplies the required governance; or
4. keep it private without remote enforcement and explicitly accept the degraded-governance risk.

Do not recommend public visibility solely because the repository currently contains no secrets. Visibility is an intellectual-property, privacy, licensing, and commercial decision. Do not purchase or upgrade a plan without explicit authorization.

## Adoption flow

1. Create the remote repository and push the approved initial default branch when authorized.
2. Set the intended default branch through `gh`.
3. Copy the base ruleset template into `.github/rulesets/protect-main.json`.
4. Configure the mandatory specialized Claude reviewer agent from `02-quality/05-automated-semantic-review.md` and `templates/REVIEW_TASK.md`. It is the primary semantic reviewer and does not depend on GitHub review quota.
5. Verify whether the approved owner, quota policy, and author identity support GitHub Copilot code review only when the human wants an additional provider signal. The base ruleset does not enable Copilot.
6. When optional Copilot review is explicitly authorized, add the `copilot_code_review` rule to the generated project ruleset, copy `templates/project-root/.github/copilot-instructions.md` to `.github/copilot-instructions.md`, and tailor it to the approved project. Land review instructions in the default branch before relying on them.
7. Apply the base ruleset before opening feature pull requests.
8. Push a feature branch and open its pull request when authorized.
9. Observe actual CI and preview check names. Do not guess provider-generated names.
10. Add stable mandatory contexts to the versioned JSON as a `required_status_checks` rule.
11. Reapply the same named ruleset; the script updates it instead of creating a duplicate.
12. Read the live ruleset through the API and record its URL and effective rules as evidence.

## Base policy

The reusable template:

- targets the repository's default branch;
- requires changes through a pull request;
- requires review conversations to be resolved;
- requires zero approvals by default so a solo owner is not locked out;
- blocks branch deletion;
- blocks force pushes;
- has no bypass actors;
- contains no automatic Copilot review rule.

Projects with independent reviewers may increase the approval count. Do not require an approval that the repository's actual ownership model cannot supply.

The specialized Claude reviewer agent is mandatory and produces the semantic-review verdict for the current head. It is separate from the implementer and starts read-only. The orchestrator may publish its English review summary as a pull-request comment for audit evidence.

The project-level Claude Code definition lives at `.claude/agents/semantic-reviewer.md`, generated from `templates/project-root/.claude/agents/semantic-reviewer.md`. Claude Code loads project subagents from this directory. The lead agent invokes it after every pull-request head change.

When `EXECUTION.md` authorizes commit-status and pull-request-comment writes, use `06-tools/github/publish-claude-review.sh` to publish a head-specific `SWEAI Review / Claude` status and one update-in-place English review comment:

```bash
.ai-engineering/.bootstrap/06-tools/github/publish-claude-review.sh pending
.ai-engineering/.bootstrap/06-tools/github/publish-claude-review.sh fail REVIEW_REPORT.md
.ai-engineering/.bootstrap/06-tools/github/publish-claude-review.sh pass REVIEW_REPORT.md
```

The helper publishes `pending`, `success`, or `failure` against the exact reviewed head. It rejects a report whose `Reviewed head:` field is not the current head — a verdict reached at an earlier commit is never published as this head's result, even when the report mentions the current SHA elsewhere, such as in a line saying a finding was fixed there. It reads the verdict from the first `Verdict:` line, so a verdict quoted later in the body cannot override the header. Run `publish-claude-review.sh check REPORT_FILE HEAD_SHA pass|fail` to validate a report offline. It and maintains one update-in-place English comment through the `<!-- sweai-builder-claude-review -->` marker instead of appending unlimited comments. The report is published verbatim, so it must contain no secrets and no raw internal reasoning. After the first status appears, add the stable `SWEAI Review / Claude` context to the versioned required-status rules and reapply the ruleset. A new push produces a new SHA with no successful review status, so merge remains blocked until the specialized reviewer passes that exact head.

## Copilot policy

GitHub Copilot review is supplementary and disabled by default. It cannot be the primary semantic-review mechanism because it may be unavailable, quota-limited, or paid.

- Copilot is not required for merge readiness.
- Lack of Copilot quota is never a blocker.
- Copilot review is requested only when `EXECUTION.md` explicitly authorizes it.
- Quota, premium-request use, and cost policy are recorded in `EXECUTION.md` before enabling it.
- Provider review never replaces the mandatory Claude reviewer.
- Provider suggestions are independently validated before any change is made.
- Automatic Copilot rules are not part of the default ruleset. `apply-repository-ruleset.sh` verifies a `copilot_code_review` rule in live state only when the project's own ruleset file declares it.

When enabled, Copilot submits comments rather than an approving or change-request review. Its review does not satisfy an approval count and does not itself block merging. The ruleset's required review-thread resolution plus the agent review-convergence loop make its findings operationally blocking until each thread is correctly dispositioned.

Automatic Copilot reviews may consume the pull-request author's applicable premium requests or AI credits. Resolve availability, review effort, drafts, every-push behaviour, and budget in `EXECUTION.md`; default to disabled and do not silently enable billable usage. Prefer coherent correction batches over one push per finding.

## Automated review convergence

The lead agent or orchestrator owns routine review processing. The human must not be given a queue like the GitHub review UI to triage manually.

1. Run the specialized Claude reviewer agent on the current head using `templates/REVIEW_TASK.md`.
2. If provider review is authorized, wait for it and fetch its submissions, inline comments, and unresolved review threads with `06-tools/github/review-pull-request.sh unresolved` or the underlying authenticated APIs.
3. Apply `02-quality/05-automated-semantic-review.md`: validate the underlying claim, classify severity, and choose a disposition.
4. Correct valid findings, add regression evidence, rerun gates, and push a coherent correction batch.
5. Post or update the Claude review evidence in English. Reply to optional provider findings with concise English evidence and resolve only addressed or disproven threads.
6. Run the Claude reviewer against the new head. Re-request optional provider review only when it remains authorized and useful.
7. Repeat until the Claude reviewer returns `PASS` for the current head, all external conversations are resolved, and no blocking finding remains.

Copilot does not consume replies on its comments, so a reply is audit evidence for humans and the orchestrator, not a conversation with Copilot. Re-review must be triggered by a new push or reviewer request.

Useful authenticated operations:

```bash
# Request Copilot review when automatic review is unavailable or a re-request is needed.
gh api --method POST \
  "repos/OWNER/REPO/pulls/PR_NUMBER/requested_reviewers" \
  -f 'reviewers[]=copilot-pull-request-reviewer[bot]'

# Fetch review threads, including GraphQL thread IDs and resolution state.
gh api graphql \
  -F owner=OWNER -F name=REPO -F number=PR_NUMBER \
  -f query='query($owner:String!,$name:String!,$number:Int!){repository(owner:$owner,name:$name){pullRequest(number:$number){headRefOid reviewThreads(first:100){nodes{id isResolved isOutdated path line comments(first:100){nodes{author{login}body url createdAt}}}}}}}'

# Resolve one correctly dispositioned thread.
gh api graphql \
  -F thread=THREAD_NODE_ID \
  -f query='mutation($thread:ID!){resolveReviewThread(input:{threadId:$thread}){thread{id isResolved}}}'
```

The bundled helper paginates review threads. Never resolve all threads blindly.

The bundled helper supports the routine operations without UI clicks:

```bash
.ai-engineering/.bootstrap/06-tools/github/review-pull-request.sh unresolved
.ai-engineering/.bootstrap/06-tools/github/review-pull-request.sh request-copilot
.ai-engineering/.bootstrap/06-tools/github/review-pull-request.sh reply COMMENT_DATABASE_ID 'Fixed in COMMIT; regression test: TEST_NAME.'
.ai-engineering/.bootstrap/06-tools/github/review-pull-request.sh resolve THREAD_NODE_ID
```

## Required status checks

Add a rule shaped like this only after the authoritative names are defined:

```json
{
  "type": "required_status_checks",
  "parameters": {
    "do_not_enforce_on_create": true,
    "strict_required_status_checks_policy": true,
    "required_status_checks": [
      { "context": "SWEAI Review / Claude" },
      { "context": "CI / lint" },
      { "context": "CI / typecheck" },
      { "context": "CI / test and build" }
    ]
  }
}
```

The values above are illustrative. Use the stable check contexts emitted by the adopted workflow and preview integration. Job names must remain unique across workflows.

## Security boundary

Do not apply repository administration from a pull-request workflow using a broadly privileged token. Apply from an explicitly authorized local or administrative context, then use read-only drift checks in CI if needed.

## Plan limitations

If live GitHub behavior contradicts the recorded preflight, stop before implementation or unattended continuation, update `EXECUTION.md`, and resolve the discrepancy. Do not wait until ruleset application after the harness is built, and do not silently weaken the protection model.
