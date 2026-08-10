#!/usr/bin/env bash

set -uo pipefail

failed=0

if command -v gh >/dev/null 2>&1; then
  gh_version="$(gh --version 2>/dev/null | sed -n '1p')"
  printf 'GitHub CLI installed: %s\n' "${gh_version:-version unavailable}"

  if gh auth status >/dev/null 2>&1; then
    gh_identity="$(gh api user --jq '.login' 2>/dev/null || printf 'identity unavailable')"
    printf 'GitHub CLI authenticated: %s\n' "${gh_identity}"
  else
    printf 'GitHub CLI authentication missing or invalid. Run: gh auth login\n' >&2
    failed=1
  fi
else
  printf 'GitHub CLI missing. Install from https://cli.github.com/ (macOS Homebrew: brew install gh).\n' >&2
  failed=1
fi

if command -v vercel >/dev/null 2>&1; then
  vercel_version="$(vercel --version 2>/dev/null | sed -n '1p')"
  printf 'Vercel CLI installed: %s\n' "${vercel_version:-version unavailable}"

  if vercel telemetry disable >/dev/null 2>&1; then
    telemetry_status="$(vercel telemetry status 2>&1)"
    if grep -Eqi 'Telemetry status:[[:space:]]*Disabled|opted out' <<<"${telemetry_status}"; then
      printf 'Vercel CLI telemetry disabled.\n'
    else
      printf 'Vercel CLI telemetry disable command succeeded, but disabled state could not be verified.\n' >&2
      failed=1
    fi
  else
    printf 'Unable to disable Vercel CLI telemetry. Run: vercel telemetry disable\n' >&2
    failed=1
  fi

  if vercel_identity="$(vercel whoami 2>/dev/null)"; then
    printf 'Vercel CLI authenticated: %s\n' "${vercel_identity}"
  else
    printf 'Vercel CLI authentication missing or invalid. Run: vercel login\n' >&2
    failed=1
  fi
else
  printf 'Vercel CLI missing. Install with: npm install --global vercel@latest\n' >&2
  failed=1
fi

if ((failed != 0)); then
  printf 'Install, authenticate, or configure every missing prerequisite, then rerun this preflight before reading GOAL.md.\n' >&2
  exit 1
fi

printf 'Provider CLI preflight passed.\n'
