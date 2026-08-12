# Claim accuracy

The largest defect class observed in the first product to record them is not a
broken function. It is a sentence that asserts what the code does not do — in a commit message, a
specification, a gate register, or a review reply. It costs a review round every
time, it survives the code it described, and no test catches it by default.

Three rules, in order of how much they buy.

## Derive what can be derived

A count, a list, a status, a filename, a date: if the answer exists in the
repository, do not write it down beside the thing that already holds it. Read it
from there in a test.

A hand-written total next to a table is the canonical instance. It is correct
when written and wrong the next time the table grows, and nothing reports it.
The same applies to a document that names which gates run, which slices shipped,
or which criteria are met.

Where a document quotes a derived figure back in prose, that repetition is part
of the claim and must be checked too. A table corrected without its prose is the
document contradicting itself, which is worse than either version alone.

This applies to the contract itself. Run `06-tools/check-contract-links.sh`
after adding, renaming, or removing a contract file, and before asserting in a
commit message that its references resolve. The script exists because that
assertion was once made from a hand-run command that reported a false positive
on a trailing full stop.

Run `06-tools/check-contract-counts.sh` after adding to or removing from any
list this contract closes with "— all N". That is the shape it reads, and the
instruction says so rather than promising coverage the tool does not have: a
list counted in some other phrasing is not looked at, and a green run would
otherwise be read as having checked it. That script exists for the same reason one
file back: the probe-hygiene list grew from four entries to five and the two
sentences introducing it had to be corrected by hand, with nothing to catch the
one that was forgotten. A contract that tells products to derive their counts
and writes its own by hand is asserting the rule rather than following it.

## Verify a scripted edit applied

A find-and-replace that matches nothing exits successfully. A commit message
written before the file is read back then describes work that does not exist.

Assert that a substitution applied and read the result before writing anything
that depends on it. This has produced false commit messages in
practice, and review was the detector in every case recorded so far.

## State what a reconstruction shows

When claiming what a test caught, what a gate rejected, or what a defect would
have done, reconstruct it. Do not reason about it.

Two failure directions, both observed on the same claim:

- **overstating** — asserting a defect escaped every check when part of the
  suite in fact caught it;
- **over-correcting** — asserting nothing caught it when something did,
  incidentally.

Both are wrong, and the second usually follows the first. The precise statement
is narrower than either and is only reachable by running the thing.

## The reviewer's part

A claim the reviewer cannot falsify is worse than an obviously wrong one.
State claims about behaviour with the input and the observed result, so a
reviewer can reproduce them or show they do not hold.
