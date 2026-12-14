#!/usr/bin/env bash
# RTK Claude Code hook: rewrites Bash commands to their rtk equivalent for token savings.
# Delegates to `rtk hook claude`, which returns updatedInput WITHOUT a permissionDecision,
# so the rewritten command still goes through the normal permission check (nothing is auto-allowed).
# The old script relied on `rtk rewrite` exiting 0; rtk >= 0.5x exits 3 on a rewrite, so it never rewrote anything.

if ! command -v rtk &>/dev/null; then
  echo "[rtk] WARNING: rtk is not in PATH; commands are not rewritten." >&2
  exit 0
fi

exec rtk hook claude
