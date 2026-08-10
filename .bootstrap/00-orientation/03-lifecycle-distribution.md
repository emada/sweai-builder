# Lifecycle distribution model

SWEAI Builder is a lifecycle dependency, not a one-time scaffold.

## Canonical repository model

- `sweai-builder` is the canonical, independently versioned lifecycle repository.
- `.bootstrap/` is the reusable engine inside the `sweai-builder` repository. Its contract remains applicable throughout the complete product lifecycle.
- A consuming product installs the complete `sweai-builder` repository as a pinned Git submodule at `.ai-engineering/`.
- The product repository commits `.gitmodules`, the `.ai-engineering` gitlink with Git mode `160000`, and its generated product-local loaders and configuration.
- The product repository does not commit the individual files contained in `.ai-engineering/`. Those files belong to the nested `sweai-builder` repository.
- A consuming product must not copy, vendor, or symlink `.bootstrap/`.
- Git mode `120000` is a symbolic link and is an invalid installation.
- A product-owned `.bootstrap/` directory is also an invalid installation.
- Updates to SWEAI Builder happen through a reviewed dependency-update pull request that advances the `.ai-engineering` gitlink to an approved SWEAI Builder commit.
- Do not create invisible cross-project drift by following an unpinned branch automatically.

The submodule gives every clone the same reviewed operating contract while preserving one canonical source. A filesystem symlink is a local convenience only: Git records the link target, not the target files, and clones outside the original workstation receive a broken dependency.

## Why a product checkout still shows `.bootstrap/`

`.ai-engineering/.bootstrap/` is visible in a product checkout because it belongs to the nested submodule repository. Its files are not stored as files in the parent product repository's history; the parent stores only the submodule commit pointer.

Verify the distinction rather than trusting the directory listing:

```bash
git ls-files --stage .ai-engineering        # expect mode 160000 and one gitlink entry
git ls-files .ai-engineering/               # expect no output; the parent tracks no files inside
git ls-files .bootstrap .bootstrap/**       # expect no output in a product repository
```

## Canonical source layout

```text
sweai-builder/
├── AGENTS.md                 # SWEAI Builder Source Loader; loads .bootstrap/AGENTS.md
├── CLAUDE.md                 # Claude Code shim: @AGENTS.md
└── .bootstrap/
    ├── AGENTS.md             # SWEAI Builder Operating Contract
    ├── README.md
    ├── install-project.sh
    ├── templates/
    └── ...
```

## Product layout

```text
product/
├── AGENTS.md                 # product loader for .ai-engineering/AGENTS.md
├── CLAUDE.md                 # Claude Code shim: @AGENTS.md
├── GOAL.md                   # initial product input
├── .claude/
│   └── agents/
│       └── semantic-reviewer.md
├── .gitmodules               # submodule URL and tracked branch
└── .ai-engineering/          # mode-160000 Git submodule: the sweai-builder repository
    ├── AGENTS.md             # source loader
    └── .bootstrap/
        └── AGENTS.md         # operating contract
```

## Loader chain and path resolution

1. The product root `AGENTS.md` initializes `.ai-engineering` recursively when `.gitmodules` declares it but the directory is not initialized.
2. It reads `.ai-engineering/AGENTS.md`.
3. That source loader resolves the operating contract at `.ai-engineering/.bootstrap/AGENTS.md`.
4. `contract:` references inside the operating contract are relative to the directory containing the contract, which is normally `.ai-engineering/.bootstrap/`. They are not relative directly to `.ai-engineering/`.
5. Product artifacts such as `GOAL.md`, `SPEC.md`, `PLAN.md`, `EXECUTION.md`, and `docs/` resolve from the product repository root.
6. A symlinked or vendored `.bootstrap/` fallback is rejected rather than used.

## Installation

Use the installer from a canonical `sweai-builder` checkout:

```bash
.bootstrap/install-project.sh \
  TARGET_DIRECTORY \
  SWEAI_BUILDER_REPOSITORY_URL \
  [SWEAI_BUILDER_BRANCH]
```

The branch argument defaults to `main`.

It initializes local Git when needed, refuses a tracked or existing product-owned `.bootstrap` path, refuses an invalid `.ai-engineering` installation, adds or recursively initializes the pinned submodule, verifies index mode `160000` and both loader layers, creates only missing product-local files, and updates `.gitignore` idempotently. It does not create a remote, a commit, a push, or any other external resource on the human's behalf.

The equivalent manual setup from the product repository is:

```bash
git init -b main
git submodule add -b main SWEAI_BUILDER_REPOSITORY_URL .ai-engineering
git submodule update --init --recursive
```

Then copy the project-root loader templates from `.ai-engineering/.bootstrap/templates/project-root/`. Commit `.gitmodules`, the `.ai-engineering` gitlink, and the generated product-local files.

## Clone and CI

Initialize the dependency after a normal clone:

```bash
git submodule update --init --recursive
```

Prefer `git clone --recurse-submodules` for new clones. CI checkout must fetch submodules recursively before it reads the operating contract or runs contract-dependent validation.

## Migration from a tracked symlink or vendored copy

When a product already tracks `.bootstrap` as mode `120000` or as ordinary files:

1. publish the canonical `sweai-builder` repository;
2. remove only the tracked symlink or vendored directory from the product;
3. add `sweai-builder` as the `.ai-engineering` submodule;
4. replace the product-root loader with `templates/project-root/AGENTS.md`;
5. add the project-level Claude reviewer definition from `templates/project-root/.claude/agents/semantic-reviewer.md`;
6. configure CI checkout to fetch submodules recursively;
7. verify mode `160000`, the pinned commit, both loader layers, and all product gates;
8. update the existing pull request and resolve the symlink or vendoring finding with that evidence.

Do not close the finding by copying the files into the product or ignoring the missing contract.

## Live development and controlled rollout

The submodule checkout is a real working copy of the canonical `sweai-builder` repository. Edits made inside the product's checked-out `.ai-engineering/` worktree are visible immediately to that product agent. They can be committed and pushed to the `sweai-builder` repository from inside the submodule, after which the product records the new gitlink commit. This provides fast local feedback without a non-portable symlink.

Edits in a different checkout of `sweai-builder` do not mutate product repositories automatically. That kind of invisible cross-project drift is intentionally prohibited.

When a product advances the gitlink, its review packet includes the engine's own commits and diff, so the dependency update is reviewed as the change it is rather than as a one-line pointer move. The canonical repository additionally carries its own `.claude/agents/semantic-reviewer.md`, scoped to engine concerns: contract coherence, both loader roles, probe coverage, consumer impact, and portability.

Do not make central changes take effect silently across every project. Publish the SWEAI Builder change, update each product's pinned submodule commit, and merge that pointer update through a normal dependency-update pull request:

```bash
git -C .ai-engineering fetch
git -C .ai-engineering checkout APPROVED_SWEAI_BUILDER_COMMIT
git add .ai-engineering
```

This creates controlled propagation:

```text
central SWEAI Builder change
→ SWEAI Builder review and release
→ product dependency-update pull request
→ product-specific validation
→ human-approved merge
```

The project never floats against an unreviewed remote branch during CI or delivery. The pinned commit is part of the project's reproducible evidence.

## Availability rule

If `.gitmodules` declares `.ai-engineering` but the directory is not initialized, run `git submodule update --init --recursive` before reading product instructions. If initialization fails, report the missing dependency and the exact recovery command. Do not replace it with a symlink or a copied directory.
