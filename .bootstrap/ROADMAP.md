# SWEAI Builder scope and roadmap

This document states what SWEAI Builder governs today, what it deliberately does not, and what the next versions add. It is a contract artifact, not marketing: an agent operating under this system must escalate in an uncovered area rather than improvise a local policy for it.

## Current scope

SWEAI Builder is a **delivery** contract. It governs an agent that changes software:

```text
discovery → specification → plan → execution contract
→ harness and gates → vertical slice → pull request
→ evidence → mandatory semantic review → convergence
→ human merge approval
```

Within that scope it is opinionated and enforced: policy as code, layered gates, negative probes proving each gate detects a real violation, declarative provider governance applied and read back live, derived rather than asserted evidence, and evidence-gated authorization.

## Known gap: operating a running system

**SWEAI Builder does not yet support observability and operations correctly, and does not pretend to.**

The lifecycle currently ends at merge. Phase 6 observes product outcomes, not system behaviour. Concretely, the following are absent:

- no telemetry, tracing, or logging profile under `06-tools/`, so `05-delivery-architecture/03-observability-flow.md` states outcomes with no implementation and no control;
- no alerting model, and therefore no definition of an alert that represents user impact;
- no deterministic incident-evidence collection, so an incident is not reconstructable;
- no runtime authorization vocabulary in `templates/EXECUTION.md`: there is no field for reading production telemetry, executing a runbook, rolling back a release, restarting or scaling a service, or silencing an alert;
- no recovery verification, so "the action ran" cannot be distinguished from "the system recovered";
- no security-scanning profile, although `06-tools/README.md` names candidate tools.

### Required behaviour until this is closed

- Treat every action against a running production system as level 4 in `01-operating-model/06-evidence-gated-authorization.md`: a human decides and performs it.
- Do not invent a local operations policy, autonomy table, or runbook authorization inside a product repository and present it as satisfying this contract.
- Record the absence explicitly in the product's `EXECUTION.md` rather than leaving it implied.
- A product that genuinely needs operational autonomy has outgrown the current version. Say so and escalate.

## Next version

Ordered by dependency, not by date. Each entry states the trigger that makes it worth building, because a profile written before a product needs it encodes speculation.

### 1. Runtime authorization vocabulary

Extend `templates/EXECUTION.md` with the permissions a running system requires, each paired with the signature that must hold when the action runs. Extend the autonomy levels to cover runbook execution and rollback.

_Trigger:_ the first product with persistent state or a backend reaching production.

### 2. Incident evidence collection

A deterministic collector that runs allowlisted read-only queries and writes a fixed-schema directory before any model is involved, so an incident starts from the same packet every time and stays reconstructable afterwards. The same shape as `06-tools/evidence/collect-review-evidence.sh`, applied to runtime.

_Trigger:_ item 1, plus a deployed service with telemetry.

### 3. Observability profile

`06-tools/` profile covering instrumentation of one operation end to end, a collector boundary between the application and the storage backends, and one alert that represents user impact and carries enough context to act. Written from a product that actually needs it.

_Trigger:_ a product whose failure is not visible from the pull request.

### 4. Responder autonomy and recovery verification

A bounded first-responder contract: structured output, a signature-gated action allowlist, versioned runbooks approved before the incident, and an independent recovery check. Escalation is the default path, not the failure path.

_Trigger:_ items 1 to 3 in place, plus a demonstrated need to act faster than a human can be reached.

### 5. Security-scanning profile

Three layers: a deterministic scanner producing machine-readable output, a model reviewing that output as evidence rather than as a verdict, and a human deciding. Every finding carries file and line evidence, a concrete abuse path, a reproduction, and a proposed fix with a regression test.

_Trigger:_ a product handling personal data, authentication, or untrusted input.

### 6. Agent capability register

`03-security-privacy/04-agent-tool-data-handling.md` is an adoption gate. A standing versioned register is missing: for each capability, its provenance, read and write scope, network reach, which secrets it can see, which credential enforces that limit, and what approval it requires.

_Trigger:_ the first project adding an MCP server or a third-party agent extension.

### 7. Non-TypeScript tool profile

`06-tools/` is TypeScript-only. A backend profile is needed before the contract can claim stack neutrality.

_Trigger:_ the first product not built in TypeScript.

### 8. Project initializer

A scaffolding command amortizes across projects. It is deferred until there are at least two products with different stacks, so that the common part is extracted from evidence rather than guessed.

_Trigger:_ the second product exists and its harness is complete.

## Explicit non-goals

Not planned, and their absence is not a gap:

- SLOs, error budgets, and burn-rate alerting;
- canary and progressive delivery, feature flags, chaos testing;
- on-call rotation, incident command, and postmortem process;
- SBOM, build provenance, artifact signing, and penetration testing;
- making SWEAI Builder itself a production application.

These are real practices. They are excluded because adopting them here would add policy nobody in this system is yet operating, which is the failure mode this contract exists to prevent.

## How to read this document

An entry in **Known gap** means the contract is silent and improvisation is prohibited. An entry in **Next version** means the work is identified and its trigger is stated. An entry in **Non-goals** means a product needing it should adopt a different or additional system, and record that decision.
