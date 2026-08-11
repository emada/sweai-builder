#!/usr/bin/env bash

# Verify every `contract:` reference in the contract resolves to a file.
#
# The commit that introduced `02-quality/06-claim-accuracy.md` asserted "every
# contract: reference resolves" in its own message, checked by hand with a
# throwaway command that reported a false positive on a trailing full stop.
# The rule that change introduced says to derive what can be derived, so this
# derives it.
#
# Usage: 06-tools/check-contract-links.sh [BOOTSTRAP_DIR]
# Exits non-zero and lists every unresolved reference.

set -euo pipefail

ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

if [[ ! -f "$ROOT/AGENTS.md" ]]; then
  echo "not a bootstrap directory: $ROOT" >&2
  exit 2
fi

missing=0
checked=0

while IFS= read -r reference; do
  # Sentence punctuation and closing markup are not part of the path.
  target="${reference#contract:}"
  target="${target%%[.,;:\`\)]}"

  [[ -z "$target" ]] && continue
  checked=$((checked + 1))

  if [[ ! -e "$ROOT/$target" ]]; then
    echo "unresolved: contract:$target"
    missing=$((missing + 1))
  fi
done < <(grep -rhoE 'contract:[A-Za-z0-9/._-]+' "$ROOT" --include='*.md' | sort -u)

if ((checked == 0)); then
  # A checker that inspects nothing reports success, which is the failure mode
  # 02-quality/04-control-effectiveness.md names first.
  echo "no contract: references found — the checker is not reading the contract" >&2
  exit 2
fi

if ((missing > 0)); then
  echo "$missing unresolved reference(s) of $checked" >&2
  exit 1
fi

echo "ok    $checked contract reference(s) resolve"
