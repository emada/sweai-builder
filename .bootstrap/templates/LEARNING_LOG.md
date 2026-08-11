# Engineering learning log

<!--
  Template for docs/engineering/learning-log.md.
  Governed by contract:01-operating-model/07-engineering-learning-loop.md.
-->

What went wrong while building this, what fixed it, and — the only part that
matters later — what would have caught it earlier.

This is not a defect tracker. A product bug a test caught is the system working.
What belongs here is the case where the system did not: the check that could not
fail, the claim nobody could falsify, the probe that proved nothing.

## How to read an entry

- **Caught by** — a gate, a review round, a probe, or a human. This field is the
  finding. A defect caught by a human is a gate that does not exist.
- **Guard** — what now fails if it recurs, naming it directly, or `none`. `none`
  is a legitimate answer and the useful one: it says this can recur. A reference
  to another entry breaks when that entry changes and cannot be checked
  mechanically.
- **Scope** — `local`, `propose`, or `promoted`. A `promoted` entry names the
  contract file it landed in, or `already covered by <file>`.

## Pending promotion

Entries below marked `propose` and not yet in a contract pull request:
**<!-- derived:pending-promotion -->0<!-- /derived -->**.

The number between those markers is **asserted** by a test, not written by one.
The test derives the count from the entries table and fails when the two
disagree; a test that rewrote the value would never report a stale count, which
is the guard-that-cannot-fail class this contract makes a mandatory reviewer
check. Until that test exists the value is a placeholder, which is why the
adoption checklist requires it before the first merge.

---

## Entries

| #   | What happened | Caught by | Fix | Guard | Scope |
| --- | ------------- | --------- | --- | ----- | ----- |

<!--
  Group entries by the class they belong to once a class has more than one
  member, and state what generalises under each. The classes are the output;
  the incidents are the input.

  Every count stated above is derived from these tables by a test. A
  hand-written total beside a table is the first defect class this log records.
-->

## What the human caught that no gate did

<!--
  The most expensive category. List them, and say plainly whether a test now
  covers each.
-->
