# Quality Gate Catalog

## Policy

- Mandatory gates block their promotion boundary.
- Every mandatory gate has a safe negative probe.
- A gate that cannot inspect its intended scope fails closed.
- The protected delivery pipeline is the only production path when adopted.

## Gate inventory

For each gate, record:

| Field                         | Value                                                               |
| ----------------------------- | ------------------------------------------------------------------- |
| Name                          |                                                                     |
| Controlled risk               |                                                                     |
| Tool or implementation        |                                                                     |
| Layer                         | editor / pre-commit / pre-push / merge CI / scheduled / post-deploy |
| Scope                         |                                                                     |
| Threshold                     |                                                                     |
| Blocking                      | Yes / No                                                            |
| Command or workflow           |                                                                     |
| Negative probe                |                                                                     |
| Probe input                   |                                                                     |
| Exception and accepting human |                                                                     |
| Expected diagnostic and exit  |                                                                     |
| Last proven                   |                                                                     |
| Owner                         |                                                                     |
| Remediation                   |                                                                     |
| Exception                     |                                                                     |

## External control evidence

For each adopted external repository or deployment control, record:

| Field                           | Value |
| ------------------------------- | ----- |
| Provider and resource           |       |
| Desired-state file              |       |
| Authorized apply mechanism      |       |
| Live resource identifier or URL |       |
| Material fields verified        |       |
| Last verified                   |       |
| Drift response                  |       |

## Layer targets

### Pre-commit

Target: seconds. Run cheap, high-signal checks on changed scope.

### Pre-push

Target: minutes. Run broad repository checks before remote work.

### Merge CI

Target: parallel and authoritative from a clean checkout. Require every mandatory job.

### Scheduled

Run expensive deep assurance without slowing the edit loop.

### Post-deploy

Validate technical behaviour and product outcomes in the deployed environment.
