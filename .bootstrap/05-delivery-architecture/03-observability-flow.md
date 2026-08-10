# Observability and flow

> **Not yet supported.** This document states outcomes with no implementation profile behind it. SWEAI Builder has no telemetry, alerting, incident-evidence, or runtime-authorization mechanism, and therefore does not govern operating a running system. Treat every action against a running production system as level 4 in `01-operating-model/06-evidence-gated-authorization.md`, and read `ROADMAP.md` before designing anything here. Do not invent a local operations policy and present it as satisfying this contract.

Observe the application and the engineering system.

## Application signals

Measure when relevant:

- errors, latency, availability, and performance;
- accessibility;
- user outcomes;
- privacy events without exposing personal data.

## Engineering-flow signals

Measure when relevant:

- intent-to-merge and merge-to-production time;
- change size and frequency;
- gate failures and rework;
- defects before and after deployment;
- agent cost, usage, and human intervention;
- compute spend by phase, task, and accepted outcome;
- concurrency, integration conflicts, and discarded agent work;
- time to verified value.

Do not use lines of code as a value metric. Throughput multipliers measure construction leverage, not product value. Optimize for useful, verified change and make compute cost visible alongside elapsed time.
