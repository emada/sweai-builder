# Tools are implementations, not rules

This directory contains replaceable tool profiles that implement bootstrap guardrails.

Adopt a tool only when it:

1. controls a named risk;
2. complements existing controls;
3. has acceptable execution and maintenance cost;
4. runs in the correct delivery layer;
5. produces useful signal instead of noise.

## Required separation

| Rule                                         | Possible implementation                            |
| -------------------------------------------- | -------------------------------------------------- |
| No secrets in Git                            | Gitleaks                                           |
| No known critical dependency vulnerabilities | OSV-Scanner, npm audit                             |
| No type errors                               | TypeScript strict                                  |
| Enforced boundaries and no new cycles        | dependency-cruiser, madge, type-aware ESLint rules |
| Effective tests                              | Stryker                                            |
| Repository quality gate                      | SonarCloud or equivalent                           |
| Advanced SAST                                | CodeQL, Semgrep, or equivalent                     |
| License policy                               | license-checker or equivalent policy tooling       |

Changing a tool does not change the rule. It only changes the control implementation.

## Profiles

- `check-contract-links.sh` — verifies every `contract:` reference in this contract resolves to a file. Run it after adding, renaming, or removing a contract file.

- `provider-cli-preflight.sh`: mandatory readiness and privacy setup for the baseline GitHub and Vercel operator CLIs; it disables Vercel CLI telemetry and verifies both authenticated identities.
- `01-typescript-web-profile.md`: baseline for a small TypeScript web application.
- `02-high-velocity-typescript-monorepo.md`: optional contract-first profile for a fleet-capable monorepo.
- `03-tailwind-css.md`: default Tailwind CSS v4 styling profile for compatible new web interfaces.
- `evidence/`: zero-dependency gate runner and review-evidence collector; both derive evidence from an actual execution and refuse to describe an obsolete head.
- `github/`: declarative GitHub repository settings applied and verified through `gh`.
- `vercel/`: Vercel project, Git integration, preview, and production-branch operating profile.

Adopt the smallest profile that satisfies the approved product and risk model. Do not use the advanced profile as a maturity badge.
