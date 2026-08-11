# Candidate profile: TypeScript web application

This is a reference profile. It is not a mandatory list and not a recommendation to install everything on day one.

| Guardrail              | Possible implementation                               | Suggested initial layer      |
| ---------------------- | ----------------------------------------------------- | ---------------------------- |
| Typing                 | TypeScript strict                                     | development / pre-commit     |
| Style and code quality | ESLint + Prettier                                     | development / pre-commit     |
| UI styling             | Tailwind CSS v4 with `@tailwindcss/vite`              | build + browser verification |
| External contracts     | Zod                                                   | application + tests          |
| Unit/integration tests | Vitest or equivalent                                  | pre-push / CI                |
| Browser tests          | Playwright or equivalent                              | CI                           |
| Mutation testing       | Stryker                                               | scheduled or targeted CI     |
| Secrets                | Gitleaks                                              | pre-commit + CI              |
| SCA                    | OSV-Scanner + npm audit                               | CI                           |
| SAST                   | CodeQL, Semgrep, or SonarCloud                        | CI                           |
| Duplication            | jscpd                                                 | CI                           |
| Boundaries and cycles  | dependency-cruiser, madge, or type-aware ESLint rules | pre-commit / CI              |
| Shell                  | ShellCheck                                            | CI                           |
| YAML                   | yamllint                                              | CI                           |
| Deployment/preview     | Vercel or equivalent                                  | CI / pull request            |

## Adoption order

1. types, formatting, lint, tests, secrets, and the adopted styling build;
2. CI, reproducible build, browser verification, and preview;
3. SCA and SAST;
4. architectural boundaries, duplication, and cycles;
5. mutation testing, performance, and more expensive controls.

## Control proof

Run a safe negative probe for every mandatory control before relying on it. Record evidence in `docs/quality/gates.md`. Pay particular attention to parsers and resolvers used by type-aware lint and dependency-graph rules; a silent empty graph is not success.

## Profile boundary

Use `02-high-velocity-typescript-monorepo.md` only when the approved architecture and fleet-readiness evidence justify contract packages, workspaces, and parallel agent execution.

Use `03-tailwind-css.md` for Tailwind-specific installation, class-detection, design-system, and verification rules. Tailwind is the default for a new compatible web UI, not a universal requirement for every project.
