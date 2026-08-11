# Engineering learning loop

`01-operating-model/04-human-agent-fleet-workflow.md` defines a learning loop for
the product: observed outcomes change the specification through explicit review.
This defines the other one. **How the work itself failed, and what should change
about the method, is also learning, and it disappears unless it is written
down.**

Every project produces defects that are not about the product at all: a document
asserting what the code does not do, a gate that passes because it matches
nothing, a probe that proved nothing. They are expected to recur across
products, because they are properties of how agents work rather than of any one
codebase — but the evidence so far is one product's log, and this file is how
that stops being true.

## Required record

Each product keeps `docs/engineering/learning-log.md`. An entry is added when
something went wrong that was not a routine defect in the product's own logic —
in particular whenever a gate, a test, or a claim turned out not to hold.

Each entry states:

- **What happened**, in enough detail to reconstruct it.
- **What caught it**: a gate, a review round, a probe, or a human. This field is
  the finding. **A defect caught by a human is a gate that does not exist**, and
  the log exists partly to count how often that happens.
- **The fix that shipped**, not the fix that was considered.
- **What guards it now**, naming the guard, or `none`. `none` is a legitimate
  and useful answer: it records that this can recur. A cell that names a guard
  must name it directly — a reference to another entry breaks the moment that
  entry changes, and cannot be checked mechanically.
- **Scope**: `local` if the lesson is about this product, `propose` if it is
  general, `promoted` once it is in a contract pull request. A `promoted` entry
  names the contract file it landed in. Where promotion found the lesson already
  covered, it says `already covered by <file>` — otherwise a later reader cannot
  tell a promoted entry from a dropped one.

Counts stated in the log are derived from its own tables by a test. A
hand-written total beside a table is the first defect class the log records.

## Promotion

A product must never edit the pinned contract in place. Entries marked `propose`
are promoted through a reviewed pull request against the SWEAI Builder
repository, and reach the product only when its pin advances through a
dependency-update pull request under `06-tools/evidence/README.md`.

The lead agent reports the count of unpromoted `propose` entries at each merge
proposal. The human decides when promotion is worth a contract change; the agent
never decides that silently.

## What this is not

It is not a defect tracker, and not a place for product bugs. A product bug that
a test caught is the system working. What belongs here is the case where the
system did not work: the check that could not fail, the claim nobody could
falsify, the probe that proved nothing.
