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

## Probe hygiene

A probe that passes proves nothing until you know **why** it passed. Five ways a probe or a check was observed to be worth less than its result suggests — all five within a single product, which is what raised them here:

- **The input was one the gate is right to ignore.** A planted secret drawn from a vendor's own documentation is allowlisted by scanners by design. The gate did not fail to reject it; it correctly declined to. Record the probe's _input_ alongside its verdict, so a reader can tell the difference.
- **The artifact was stale.** A probe run against a cached build, a reused preview server, or a previous container tests the code the probe was meant to change. Rebuild, or verify the artifact carries the change, before believing the result.
- **The fixture could not break the thing it guards.** A layout probe built from hyphenated words cannot test unbreakable text, because the renderer breaks on hyphens. A fixture must be capable of producing the failure the gate exists to catch.
- **The probe tested a copy of the mechanism.** When a check and its own tests hold separate copies of the same patterns, mutating the live one leaves the tests green. Probe the code that runs, not a duplicate of it.
- **The check read something the environment it runs in does not have.** Observed: a test resolving paths inside a private submodule passed where the submodule was initialized and failed on every row in the clean checkout — not because the thing it guards broke, but because the thing it reads is absent. That failure was loud. The quiet one is the naive fix: an early `return` where the input is missing reports success for a check that never ran, where an explicit skip reports a skip. Verify a new check in the environment that will run it, not only in the one that wrote it, and place it under `contract:02-quality/02-layered-gates.md`.

"The logs already show it" is not a probe. Deployment logs, passing runs, and green boards show that a control _succeeded_; they say nothing about whether it _rejects_. Those are different claims and only the second is what a gate is for.

Cost is not a reason to skip a probe, but a probe that would put a broken artifact into a shared system — a failed release in a deployment history, a credential-shaped string in remote history, a vulnerable lockfile on a shared branch — is refused rather than run. A preview deployment on a branch that never merges is not such a case; check whether a safe path exists before refusing.

A refused probe leaves the gate **unproven**, and an unproven mandatory gate is unresolved risk. Dispose of it explicitly:

1. Find a substitute that still forces a rejection — a throwaway clone, a scratch lockfile, a deliberately failing check on a feature pull request, or the provider's own rule-evaluation output. Most refusals have one.
2. Where the probe reaches the tool but not the wiring around it — a scanner run locally against an action that runs it in CI — record which part was exercised and which was not. Do not absorb the gap into the word "proven".
3. Where no safe path exists at all, record it as a named exception with its reason and obtain explicit human risk acceptance. An agent never accepts that risk silently, and `03-definition-of-done.md` is not satisfied until the human has.

## A gate can stop matching

A gate keyed to the shape of what it inspects fails silently when that shape changes, and reports success while checking nothing. Observed forms:

- a regular expression that no longer matches after a phrasing change, a hyphen, or a line wrap;
- an assertion whose captured value is never compared;
- a selector that resolves to nothing after a rename;
- an exemption or ignore rule broader than the reason recorded beside it.

Two consequences. First, a check must assert that it matched something, not only that nothing was wrong. Second, when a class of defect keeps escaping one guard after another, stop adding guards and **invert the burden**: enumerate everything in scope and require each item to be either covered or listed as an exception with a reason. A list of exceptions that is itself checked for staleness converges; a growing list of specific guards does not.

## External controls

For repository rules, deployment policies, secrets, environments, and integrations:

1. version the intended state where the provider supports it;
2. apply through an authenticated and explicitly authorized administrative context;
3. read live state back through the provider API;
4. compare material live fields with intended state;
5. record the live resource URL or identifier and verification result.

Never run a negative probe that could modify or delete the protected production branch if the protection is absent. Prefer provider rule-evaluation evidence or a deliberately failing check on a feature pull request.
