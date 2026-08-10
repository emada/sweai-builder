# Agent and tool data handling

## Default posture

Coding agents receive source code and project context, not unrestricted organisational data.

## Before enabling a model, MCP server, plugin, telemetry integration, or hosted coding environment

1. Identify the data it can read, transmit, store, or derive.
2. Identify the provider, processing region, retention period, training policy, and deletion mechanism.
3. Apply least-privilege filesystem, network, credential, and tool access.
4. Record approved purposes and prohibited data classes.
5. Define how access is revoked and how stored data is deleted.
6. Add the provider to privacy and supply-chain records when applicable.

## Prohibited by default

- production databases and exports;
- personal, health, financial, or authentication data;
- customer confidential material outside the approved project scope;
- secrets or credentials in prompts and traces;
- unrestricted access to cloud, messaging, or production administration tools.

Exceptions require explicit human authorization and risk-proportionate privacy and security review.

## Tool telemetry default

Disable optional coding and provider CLI telemetry when the tool exposes a supported opt-out and the project does not explicitly require participation. Verify the effective setting instead of assuming the command worked. For the baseline Vercel profile, run `vercel telemetry disable` and confirm with `vercel telemetry status` during Phase 0.
