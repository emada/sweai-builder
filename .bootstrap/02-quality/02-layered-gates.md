# Layered gates

Run each check at the cheapest layer that provides sufficient confidence.

| Layer              | Target latency          | Purpose                                   | Examples                                                                                             |
| ------------------ | ----------------------- | ----------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| Editor/development | immediate               | Fast author feedback                      | types, diagnostics, focused tests                                                                    |
| Pre-commit         | seconds                 | Block cheap, high-signal defects          | touched-workspace types, lint, formatting, secrets, architecture, changed-file coverage, duplication |
| Pre-push           | minutes                 | Validate the repository more broadly      | full tests, repo-wide types, build, dependency and vulnerability checks                              |
| Merge CI           | minutes, parallel       | Authoritative clean-checkout verification | lint, types, architecture, tests and build, quality analysis, secrets, configuration validation      |
| Scheduled          | expensive, asynchronous | Deep assurance outside the edit loop      | advanced SAST, mutation testing, license compliance, long-running performance checks                 |
| Post-deploy        | continuous              | Validate real behaviour                   | errors, performance, availability, user outcomes                                                     |

## Rules

- A mandatory gate blocks promotion on failure.
- All required merge jobs must pass before deploy or merge.
- If the delivery pipeline is the declared production path, disable alternate automatic deployment paths.
- Gates report actionable remediation.
- Put slow checks in the correct layer. Do not turn commits into a waiting ritual.
- Keep `main` protected and deployable.
- Change owners fix material violations in their changed scope. They do not inherit unlimited repository debt.
