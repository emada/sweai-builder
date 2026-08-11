# Advanced profile: high-velocity TypeScript monorepo

This optional profile implements a contract-first, fleet-capable delivery system. Do not apply it to a small application unless the approved plan justifies its complexity.

## Entry conditions

- `SPEC.md`, `PLAN.md`, and `EXECUTION.md` are approved.
- The baseline TypeScript web profile is operational.
- Mandatory controls have negative-probe evidence.
- Workspaces have explicit ownership and dependency boundaries.
- At least two bounded tasks are safe to execute independently.

## Structural defaults

| Concern             | Candidate implementation                                                                  |
| ------------------- | ----------------------------------------------------------------------------------------- |
| Repository          | TypeScript monorepo with workspace-aware package manager and task runner                  |
| Shared contracts    | One package for TypeScript types, Zod schemas, ports, and stable fixtures                 |
| Service integration | HTTP or another explicit protocol; no direct service-internal imports                     |
| Persistence         | One owned persistence model per stateful service; no unapproved cross-service data access |
| Authentication      | Shared, read-only platform libraries or services with explicit authorization policy       |
| Feature release     | Central feature flags; incomplete features deploy dark                                    |
| Agent isolation     | Git worktree or equivalent workspace per concurrent task                                  |

These are defaults for a deliberately distributed system, not universal architecture requirements.

Web application workspaces use the styling profile in `03-tailwind-css.md` when compatible. Share product tokens and components through an explicitly owned UI package only when more than one application genuinely needs them; do not create a shared package pre-emptively.

## Reference benchmark topology

One concrete high-velocity benchmark may use:

- multiple NestJS services, each with an owned PostgreSQL database and Prisma schema;
- React and Vite applications for distinct user and operator experiences;
- a canonical contracts package with types, Zod schemas, ports, and seed data;
- shared authentication libraries or services;
- a central feature-flag service;
- GitHub Actions as the protected delivery path;
- service hosting and web hosting on separate providers suited to each workload.

Treat this as an example of the pattern. Do not reproduce its service count, databases, frameworks, or vendors unless the approved product and architecture justify them.

## Fast commit gates

Target: actionable feedback in seconds.

| Guardrail    | Candidate implementation                                                                | Starting policy                                                                     |
| ------------ | --------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Secrets      | Gitleaks; lockfile-managed equivalent locally when a system binary cannot be guaranteed | Block correctly shaped synthetic secrets                                            |
| Lint         | ESLint type-aware with zero warnings                                                    | Block all errors and warnings                                                       |
| Formatting   | Prettier                                                                                | Block drift in adopted source files                                                 |
| Shell        | ShellCheck                                                                              | Block material findings                                                             |
| YAML         | yamllint                                                                                | Block invalid or non-compliant configuration                                        |
| Types        | TypeScript strict by touched workspace                                                  | Include `noUncheckedIndexedAccess` and `exactOptionalPropertyTypes` when compatible |
| Architecture | dependency-cruiser and/or type-aware import rules                                       | Block forbidden directions and cycles                                               |
| Coverage     | changed-file coverage                                                                   | Start at 85% unless the project approves another threshold                          |
| Duplication  | jscpd or equivalent                                                                     | Start below 3% in changed scope                                                     |

## Pre-push gates

- full test suite;
- repository-wide type checking;
- reproducible build;
- blocking dependency audit;
- OSV-Scanner or equivalent known-vulnerability scan.

## Merge CI

Run authoritative checks from a clean checkout. Parallelize independent jobs:

1. lint and formatting;
2. type checking;
3. architecture boundaries and cycles;
4. tests, coverage, and build;
5. SonarCloud or equivalent code-quality analysis and quality gate;
6. secret scanning, including relevant history;
7. configuration validation.

Require all jobs before merge or production deployment.

## Scheduled deep assurance

Run expensive checks outside the edit loop:

- CodeQL or equivalent advanced SAST;
- Stryker mutation testing, starting at an 80% mutation score where applicable;
- license-policy compliance;
- long-running performance, resilience, and dependency checks justified by risk.

## Delivery defaults

- Use pull-request previews for user-facing applications when authorized.
- Make the protected CI/CD pipeline the only production path.
- Disable alternate provider auto-deploy paths that can bypass required gates.
- Deploy from protected `main` only after all required gates pass.
- Keep incomplete features dark behind flags.

## Control proof

Before trusting this profile, execute and record safe negative probes for types, lint, forbidden imports, cycles, secrets, hooks, coverage, duplication, dependency scanning, and deployment-policy assertions. A zero-exit check that silently skipped its target is a failed control.

## Scaling rule

Start with two concurrent agents. Increase only when integration conflicts, discarded work, gate latency, compute spend, and human review load remain acceptable.
