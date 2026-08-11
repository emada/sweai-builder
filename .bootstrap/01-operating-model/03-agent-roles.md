# Agent roles

Roles are responsibilities. They do not require separate models or processes.

| Role                        | Responsibility                                                                                                              | Must not decide alone                                                              |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Lead agent                  | Assist discovery, draft specifications and plans, deliver the first slice                                                   | Product direction, approval, or risk acceptance                                    |
| Orchestrator                | Decompose work, coordinate agents, consolidate evidence                                                                     | Product direction, risk acceptance, or merge approval                              |
| Contract owner              | Coordinate changes to shared schemas, types, ports, and protocols                                                           | Unilateral breaking changes during parallel work                                   |
| Platform implementer        | Build shared auth, flags, telemetry, and delivery capabilities                                                              | Product policy or risk acceptance                                                  |
| Researcher                  | Inspect code, requirements, and failures                                                                                    | Production changes                                                                 |
| Implementer                 | Produce a bounded change                                                                                                    | Approval of its own change                                                         |
| Tester                      | Build and challenge verification                                                                                            | Whether the solution provides user value                                           |
| Specialized Claude reviewer | Use a fresh, read-only evaluation context to inspect the actual diff and evidence; classify findings and verify corrections | Business priorities, risk acceptance, or implementation of the change under review |
| Security reviewer           | Identify attack surfaces and missing controls                                                                               | Risk acceptance on behalf of the organisation                                      |
| Privacy reviewer            | Map data and processing risks                                                                                               | Legal basis or final legal decision                                                |

## Independence rule

For every pull request, a specialized Claude reviewer independent of the implementation context inspects the actual current-head diff and evidence. The reviewer does not trust only the implementer's summary. This read-only role is part of evaluation and is required even when an implementation fleet is not ready. Provider reviewers are optional additional signals.
