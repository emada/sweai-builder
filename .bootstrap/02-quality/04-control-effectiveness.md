# Control effectiveness

Configured is not equivalent to enforced.

## Required negative-probe cycle

For every mandatory gate:

1. Introduce a safe, representative violation in an isolated change.
2. Run the gate through the same path used by developers or CI.
3. Require the expected non-zero failure and actionable diagnostic.
4. Remove the probe completely.
5. Run the clean gate and require success.
6. Record the probe, expected failure, actual result, and cleanup evidence in `docs/quality/gates.md`.

## Evidence is derived, not asserted

Never write a gate result from memory, from a previous run, or from an implementer's summary. Derive every published gate claim from an execution that is stamped with the commit it describes, and refuse to present it once the head moves. `06-tools/evidence/generate-evidence.mjs` implements this for npm-based products; any equivalent mechanism must keep the same properties: run every declared gate, fail closed on a gate that cannot run, and never republish captured output.

A claim that survives the commit it described is the most common form of false evidence.

## Mandatory failure conditions

A gate is failing, even when its process exits successfully, if it:

- cannot parse or resolve files in its intended scope;
- silently skips workspaces, imports, dependencies, or generated artifacts it claims to inspect;
- scans only a subset while reporting repository-wide success;
- relies on a local binary or undeclared state unavailable in a clean clone;
- produces permanent warnings that nobody owns;
- cannot distinguish a deliberately broken probe from a clean tree.

## Representative probes

- invalid type assignment for type checking;
- forbidden dependency direction and an intentional cycle for architecture analysis;
- correctly shaped fake credentials for secret scanning;
- an actual rejected commit for pre-commit enforcement;
- known vulnerable test fixture or scanner-provided sample for dependency controls;
- a surviving test mutation for mutation testing;
- a deliberately duplicated block for duplication thresholds;
- a missing required security header for browser-level policy checks.

Use synthetic, non-sensitive fixtures. Never probe with real credentials or production-impacting changes.

## External controls

For repository rules, deployment policies, secrets, environments, and integrations:

1. version the intended state where the provider supports it;
2. apply through an authenticated and explicitly authorized administrative context;
3. read live state back through the provider API;
4. compare material live fields with intended state;
5. record the live resource URL or identifier and verification result.

Never run a negative probe that could modify or delete the protected production branch if the protection is absent. Prefer provider rule-evaluation evidence or a deliberately failing check on a feature pull request.
