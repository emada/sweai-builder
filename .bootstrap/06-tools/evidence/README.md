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
  "gates": [{ "id": "typecheck", "command": "npm run typecheck", "result": "PASS", "exitCode": 0, "durationMs": 1240 }]
}
```

Failure output is retained in the JSON as a truncated tail for local diagnosis. It is deliberately absent from the rendered Markdown.

## Relationship to the other controls

This tool records that gates ran and what they returned. It does not establish that a gate is effective — that is the negative-probe cycle in `02-quality/04-control-effectiveness.md`, whose result belongs in `docs/quality/gates.md`. Passing evidence over an ineffective gate is still a failing control.

The rendered report uses the marker `<!-- sweai-builder-evidence -->` so a pull-request comment can be updated in place, matching the convention in `06-tools/github/publish-claude-review.sh`.

## Proof

`test-evidence.sh` runs 24 negative probes over temporary local Git repositories: stale head, dirty worktree, missing script, zero gates, absent repository, foreign schema, failing result, no short-circuit on the first failure, and no gate output in the published report.

```bash
.bootstrap/06-tools/evidence/test-evidence.sh
```

The probes run in this repository, not in every consuming product. A product still proves that its own gates inspect their intended scope.
