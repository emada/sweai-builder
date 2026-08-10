# Human + Agent Fleet workflow

## Local preflight

Initialize local Git automatically before product discovery. Then complete one operator-availability checkpoint before reading the goal. Require the human to install and authenticate both GitHub CLI and Vercel CLI when missing; verify them with `gh auth status` and `vercel whoami`. Inspect provider identities and capabilities read-only; resolve repository visibility, account-plan compatibility, branch governance, hosting preferences, permissions, free-tier policy, metered-usage ceilings, procurement boundaries, and fallbacks that could block unattended work. Record them in draft `EXECUTION.md`. Do not create commits, remotes, hosting projects, subscriptions, or other external resources during preflight. Reconcile these defaults with product-specific needs during discovery and planning.

## Control plane

The human defines product direction, what good means, acceptable risk, and whether work may integrate or release.

## Discovery plane

One lead agent helps the human frame the problem, expose assumptions, compare options, and produce a draft specification. The same early checkpoint captures an execution contract so foreseeable repository, hosting, permission, cost, and autonomy questions do not interrupt unattended work later. An implementation fleet is prohibited while product direction is unresolved.

## Execution plane

After specification, plan, and execution-contract approval, agents execute bounded tasks. Parallel agents work only on independent scopes in isolated workspaces. Approved unattended execution continues across slices until a recorded stop condition occurs.

## Evaluation plane

Tests, contracts, types, architecture checks, SAST, SCA, secret scanning, privacy controls, and CI evaluate generated work at machine speed. Every mandatory control is proven by a safe negative probe and must fail closed when it cannot inspect its target. A specialized Claude reviewer agent in a fresh context inspects the current-head diff against intent and evidence. Optional provider review comments are fetched and processed automatically when authorized. Reviewers supplement deterministic controls but do not accept risk.

## Integration plane

An orchestrator validates actual diffs and evidence, integrates compatible changes, reruns authoritative gates, and drives every provider and independent-review finding to a recorded disposition. It continues the review, repair, re-review, and CI loop until the current pull-request head is green with no blocking findings or unresolved threads. The human receives one consolidated merge proposal and owns merge and release approval.

## Learning loop

Observed product and technical outcomes feed back into human-led discovery. Product learning changes the specification through explicit review, not silent implementation drift.
