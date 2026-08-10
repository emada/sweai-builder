# Language policy

English is the canonical engineering language.

## Human conversation

- The human may communicate in Portuguese or any other language.
- The agent may reply conversationally in that language.
- A conversational language choice never changes the repository language.

## Repository and provider artifacts

Every agent-authored artifact that is committed, pushed, or published must be in English:

- source identifiers and code comments, unless an external protocol fixes another value;
- Markdown and documentation;
- specifications, plans, and execution contracts;
- architecture decisions;
- configuration;
- branch names;
- commit messages;
- pull-request titles and bodies;
- issue text;
- inline review comments;
- review replies;
- resolution evidence;
- release notes;
- changelogs;
- agent review reports;
- messages published to GitHub, Vercel, or another provider;
- test names and agent-authored operational diagnostics.

## Exceptions

- User-facing product copy may use another language when `SPEC.md` explicitly requires that locale.
- Localization resources may contain approved localized product text. Store it through the project's localization mechanism; it is not an exception for engineering artifacts.
- `GOAL.md` may temporarily contain the user's original problem statement in Portuguese or another language before the first commit.

## Initial input

Before the first commit, create or confirm a canonical English representation of non-English product input without inventing requirements. Preserve the original meaning and clarify semantic ambiguity with the human rather than translating it into invented requirements.

## Enforcement

No non-English agent-authored artifact may be pushed merely because the current conversation is not in English. The specialized Claude reviewer checks this policy on every reviewed head, and a violation is a finding like any other.
