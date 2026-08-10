# Architecture for parallel agent work

Use this pattern only when the approved plan contains enough independent work to justify a fleet.

## Contract first

- Establish one canonical source for cross-boundary contracts before parallel implementation begins.
- Include only genuinely shared contracts: types, runtime schemas, ports, protocol definitions, and stable fixtures.
- Treat contract changes as coordinated work. Do not allow independent agents to mutate the same contract concurrently.
- Validate inputs and outputs at runtime boundaries. Static types alone do not protect network or persisted data.

## Isolation

- Assign each task one owned module, workspace, service, or application whenever possible.
- Use isolated worktrees or equivalent workspaces for concurrent agents.
- Prevent direct imports across service boundaries when services are intended to integrate through a protocol.
- Give each stateful service ownership of its persistence model. Cross-service data access must use an approved contract.
- Make forbidden dependency directions and cycles mechanically enforceable.

## Platform capabilities

Build shared authentication, authorization, feature-flag, telemetry, and delivery mechanisms as stable platform capabilities before feature agents depend on them. Keep feature agents from creating incompatible local versions.

## Integration

- Agents propose commits from isolated scopes. They do not merge their own work.
- The orchestrator reviews actual diffs and evidence, then integrates compatible commits.
- Run authoritative repository-wide gates after combining parallel changes.
- Resolve contract conflicts centrally rather than allowing agents to work around them.

## Release safety

- Deploy and release are separate events.
- Ship incomplete features dark when feature flags are adopted.
- Do not enable a feature until its integrated acceptance evidence passes.

## Simplicity rule

For a small application, prefer modules in one deployable system. Promote a boundary to a separate service or database only when its domain ownership, scaling, security, availability, or parallel-delivery benefit exceeds its operational cost.
