# Privacy, GDPR, and APPs

Collect the minimum data. Use it only for explicit purposes. Protect people by default.

## Required questions before collecting data

1. Is the data necessary?
2. What specific purpose does it serve?
3. What legal basis applies?
4. Where is it stored and processed?
5. Who can access it?
6. What is the retention period?
7. How can it be accessed, corrected, exported, or deleted when applicable?
8. Can the feature be delivered without it?

## Guardrails

- data minimization;
- explicit purpose limitation;
- private defaults;
- planned retention and deletion;
- encryption and least-privilege access;
- remove or redact PII from logs;
- justify cookies, analytics, and trackers;
- record subprocessors and international transfers;
- perform privacy impact review for material changes.

## AI-assisted engineering

- Treat external model providers, coding-agent services, telemetry providers, and hosted development tools as potential processors or subprocessors.
- Do not place production personal data, customer confidential data, credentials, or regulated records into prompts, traces, eval datasets, or agent memory without explicit authorization and appropriate controls.
- Record model-provider data retention, training usage, region, access controls, and deletion capabilities when relevant.
- Use synthetic or irreversibly anonymised data for development and evaluation whenever possible.
- Ensure logs and agent traces follow the same retention and access rules as other project data.

Automation does not replace legal judgment. Escalate legal decisions to appropriate human review.
