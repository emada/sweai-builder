# Evidence-gated authorization

Confidence is not permission.

A model supplies confidence. Code outside the model enforces permission. An instruction file that tells an agent it is read-only is not the same control as a read-only credential, and an agent that is certain it may act has not thereby been authorized.

## The primitive

Authorization is a predicate over evidence, evaluated outside the agent that wants to act.

```text
action is permitted
  ⟺ a named signature holds
      ∧ the signature was defined before the action was proposed
      ∧ the signature is machine-checkable
```

A signature is a named, mechanically evaluable condition over observed state. It is not a model's assertion that the condition holds, and not a human's recollection that it held earlier.

An action may proceed automatically only when all of these are true:

- the evidence satisfies a signature that was named and approved beforehand;
- the signature is checked by code, not asserted by the agent;
- the action affects one bounded target;
- the action is reversible or safe to repeat;
- no security, authorization, sensitive-data, or data-integrity question is open;
- an independent check can confirm the result;
- the approved time, attempt, and spend budget is not exhausted.

Anything else escalates with a report of what was observed, what was attempted, what remains unknown, and the safest next step for a person.

## Autonomy levels

Grade permission by reversibility and blast radius, not by how confident the agent is or which tool it happens to hold.

| Level | Action class                                                                                                         | Policy                                   |
| ----- | -------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| 0     | Read-only inspection of local or remote state                                                                        | Automatic                                |
| 1     | Local change: edit, run gates, create a local commit                                                                 | Automatic within `EXECUTION.md`          |
| 2     | Reversible remote publication: push a branch, open or update a pull request, publish evidence or a review verdict    | Automatic only while its signature holds |
| 3     | Change to governance or shared configuration: repository rules, required status contexts, pinned dependency versions | A human reviews; never auto-merged       |
| 4     | Irreversible, production-affecting, security-relevant, procurement, or novel action                                  | A human decides and performs it          |

A level is a ceiling, not a grant. `EXECUTION.md` may authorize less; it may never authorize more than the signature supports.

## Named signatures in this system

Each of these is already enforced by code, and each is an instance of the same primitive:

| Signature            | Holds when                                                                                               | Enforced by                                      |
| -------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| `evidence-current`   | The evidence commit equals `HEAD`, the worktree is clean, and every declared gate passed                 | `06-tools/evidence/generate-evidence.mjs verify` |
| `review-current`     | The review report names the current pull-request head and records `Verdict: PASS`                        | `06-tools/github/publish-claude-review.sh`       |
| `ruleset-verified`   | The live ruleset read back through the provider API satisfies the baseline protection assertions         | `06-tools/github/apply-repository-ruleset.sh`    |
| `installation-valid` | `.ai-engineering` is index mode `160000`, its commit is initialized, and both loader layers are readable | `install-project.sh`, Phase 0                    |

When a new authorized action is introduced, name its signature and implement the check before granting the action, not after.

## Anti-patterns

- **Permission as a flat list.** A `Yes`/`No` field records intent but checks nothing at the moment of action. Pair every `Yes` with the signature that must hold when the action runs.
- **Self-attested evidence.** An agent reporting that gates passed is not evidence that gates passed. Derive it from an execution, per `contract:02-quality/04-control-effectiveness.md`.
- **Signature defined after the fact.** A condition invented to justify an action already taken is a rationalization. Approve signatures before incidents and before actions.
- **Confidence escalation.** A higher reasoning effort, a stronger model, or an `Auto` interface mode never raises the permitted level.

## Scope

This document currently defines authorization for **delivery** actions: changing a repository, publishing evidence, and configuring provider governance.

It does not yet define authorization for **operating a running system** — reading production telemetry, executing a runbook, rolling back a release, restarting or scaling a service, or silencing an alert. That vocabulary is absent by design rather than by oversight; see `contract:ROADMAP.md`.

Until it exists, treat every action against a running production system as level 4. Do not improvise a local policy for it.
