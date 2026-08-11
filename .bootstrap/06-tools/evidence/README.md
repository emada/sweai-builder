# Gate evidence profile

Engineering evidence must be derived from an execution, never asserted from memory.

`generate-evidence.mjs` runs the gates a product declares, records what actually happened, and stamps the result with the commit it describes. `verify` then refuses any evidence that does not describe the current head of a clean worktree.

This exists because asserted evidence decays. A pull-request body that claims "all gates pass" keeps claiming it after the next push, and a claim that "every gate was proved" is not falsifiable by reading it. Both are corrected by deriving the statement from a run instead of writing it.

## Constraints

- **Zero dependencies.** Node built-ins only. A product mounts SWEAI Builder as a Git submodule with no install step, so anything requiring `npm install` cannot run from here.
- **Fail closed.** A missing gate list, a gate naming a script that does not exist, a dirty worktree, or a missing commit is an error, never a silent `PASS`.
- **Run every gate.** Stopping at the first failure reports one problem and hides the rest.
- **Never publish raw gate output.** A secret scanner prints the secret it found, and the rendered report is published verbatim.

## Declaring gates

Gates are npm script names listed in the product's `package.json`, next to the scripts they reference:

```json
{
  "scripts": {
    "typecheck": "tsc --noEmit",
    "lint": "eslint .",
    "test:coverage": "vitest run --coverage",
    "build": "vite build"
  },
  "sweai": {
    "gates": ["typecheck", "lint", "test:coverage", "build"]
  }
}
```

Every listed gate is blocking. A gate that is not blocking is not a gate. A gate naming a script that does not exist is rejected: a control that cannot run is not a passing control.

Do not introduce a separate gate-definition file. The list belongs beside the scripts it names, so the two cannot drift.

## Usage

From a product with SWEAI Builder installed:

```bash
node .ai-engineering/.bootstrap/06-tools/evidence/generate-evidence.mjs run --markdown report.md
node .ai-engineering/.bootstrap/06-tools/evidence/generate-evidence.mjs verify
```

`run` exits non-zero when any gate fails. `verify` exits non-zero unless the evidence describes the current head, the worktree is clean, and every gate passed. Run `verify` before publishing the report or claiming readiness.

`--gate NAME` overrides the declared list for a one-off run. `--cwd DIR` targets another directory. `--output FILE` and `--markdown FILE` relocate the artifacts.

## Evidence is an artifact, not a source

Never commit `evidence.json` or the rendered report. Writing a tracked evidence file would dirty the worktree it describes, and committing it would change the very head it is stamped with. The project-root `.gitignore` template already excludes them.

```json
{
  "schema": "sweai-builder/evidence@1",
  "generatedAt": "2026-08-10T05:38:00.000Z",
  "commit": "18cb666...",
  "branch": "chore/s0-harness",
  "worktreeClean": true,
  "result": "PASS",
  "gates": [
    {
      "id": "typecheck",
      "command": "npm run typecheck",
      "result": "PASS",
      "exitCode": 0,
      "durationMs": 1240
    }
  ]
}
```

Failure output is retained in the JSON as a truncated tail for local diagnosis. It is deliberately absent from the rendered Markdown.

## Review evidence

`collect-review-evidence.sh` builds the packet the mandatory semantic reviewer starts from. It runs allowlisted read-only commands and writes a fixed-schema directory before any model is involved:

```bash
.ai-engineering/.bootstrap/06-tools/evidence/collect-review-evidence.sh origin/main
```

```text
review-evidence/<head-sha>/
  manifest.json      schema, base, head, generation time, inventory
  commits.txt        base..head, oldest first
  changed-files.txt  paths changed between base and head
  diff.patch         the actual base-to-head diff
  gates.json         gate evidence, only when it describes this head
  submodule.json     .ai-engineering installation integrity
  checks.json        provider check status, when reachable
  artifacts.json     which approved product artifacts exist, by path

  dependency-update.json     only when the .ai-engineering gitlink moved
  dependency-commits.txt     the engine commits that move introduced
  dependency-update.patch    the engine diff behind the one-line pointer move
```

A dependency update is the case a parent diff hides: advancing SWEAI Builder appears as a single changed line, so an engine change would otherwise be reviewed more weakly than a product change. The collector detects the move and emits the submodule's own commits and diff. When both commits are not reachable locally it says so, and the reviewer must treat the engine change as unreviewed rather than approve the pointer.

Three properties make the packet trustworthy:

- **Same shape every round.** When the lead agent assembles context ad hoc, review round 3 and round 5 are not comparable and the review cannot be reconstructed later.
- **Absent is recorded, not omitted.** Gate evidence describing another commit is reported as `stale` and excluded rather than copied in. A missing submodule reports `modeValid: false`, never an empty field the reader may misread as fine.
- **A hidden change is surfaced.** A gitlink move, addition, or removal is detected and its real diff emitted; the pointer alone is never presented as the change.
- **An explicit base is honoured or refused.** Passing a base that does not resolve is an error; substituting a different one would produce a packet describing a comparison nobody requested.

The collector gathers evidence. It does not judge, and it never invokes a model.

## Relationship to the other controls

This tool records that gates ran and what they returned. It does not establish that a gate is effective — that is the negative-probe cycle in `02-quality/04-control-effectiveness.md`, whose result belongs in `docs/quality/gates.md`. Passing evidence over an ineffective gate is still a failing control.

The rendered report uses the marker `<!-- sweai-builder-evidence -->` so a pull-request comment can be updated in place, matching the convention in `06-tools/github/publish-claude-review.sh`.

## Proof

```bash
.bootstrap/06-tools/evidence/test-evidence.sh         # 24 probes
.bootstrap/06-tools/evidence/test-review-evidence.sh  # 39 probes
```

`test-evidence.sh` probes stale head, dirty worktree, missing script, zero gates, absent repository, foreign schema, failing result, no short-circuit on the first failure, and no gate output in the published report.

`test-review-evidence.sh` probes the fixed schema, that every emitted JSON parses, no diff to review, absent repository, an unresolvable base, stale gate evidence excluded, current gate evidence included, a missing submodule reported rather than assumed valid, a gitlink move emitting the engine diff while the parent diff shows only the pointer, and that the collector invokes no model or network command.

The probes run in this repository, not in every consuming product. A product still proves that its own gates inspect their intended scope.
