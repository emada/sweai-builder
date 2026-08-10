# SWEAI Builder Source Loader

The directory containing this file is the SWEAI Builder source root. SWEAI Builder is a lifecycle dependency, not a product.

Before doing any work, read and follow `.bootstrap/AGENTS.md`, resolved relative to this file's directory. That file is the SWEAI Builder Operating Contract. Resolve every `contract:` reference inside it relative to the directory that contains it, which is `.bootstrap/`.

This loader has exactly two valid roles.

## Canonical source checkout

The repository root is `sweai-builder/` and the operating contract is `.bootstrap/AGENTS.md`.

Work performed here changes SWEAI Builder itself. Record the installation type as `Canonical SWEAI Builder source repository`. This repository does not contain itself as a submodule and is the only installation-type exception in the contract.

## Installed product dependency

The complete `sweai-builder` repository is mounted in the product as a pinned Git submodule at `.ai-engineering/`. This file is then `.ai-engineering/AGENTS.md` and the operating contract is `.ai-engineering/.bootstrap/AGENTS.md`.

`.ai-engineering/.bootstrap/` is visible in a product checkout because it belongs to the nested submodule repository. Its files are not stored as files in the parent product repository's history; the parent stores only the submodule commit pointer.

Resolve product artifacts such as `GOAL.md`, `SPEC.md`, `PLAN.md`, `EXECUTION.md`, and `docs/` from the product repository root, never from this directory.

When the user says `run`, `start`, or equivalent, execute the state-aware workflow defined by the operating contract.

## Installation integrity

Do not vendor, copy, or symlink `.bootstrap/` into a product repository. A product installs the complete `sweai-builder` repository as a submodule and commits only `.gitmodules`, the `.ai-engineering` gitlink in Git mode `160000`, and its own product-local loaders and configuration. Git mode `120000` is a symbolic link and is an invalid installation. A product-owned `.bootstrap/` directory is also an invalid installation.

Advance the pinned SWEAI Builder commit only through a reviewed dependency-update pull request in the product. Never follow an unpinned branch automatically.

If `.bootstrap/AGENTS.md` is missing or cannot be read, stop and report the exact problem and the recovery command `git submodule update --init --recursive`.
