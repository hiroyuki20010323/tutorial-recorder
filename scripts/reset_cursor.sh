#!/usr/bin/env bash
# Reset the recording workspace and open a fresh Cursor window for it.
#
# IMPORTANT: this script must NOT quit Cursor. The skill is expected to be
# invoked from a terminal hosted inside Cursor itself (Cursor's integrated
# terminal running `claude`). Killing Cursor would also kill the running
# claude process and abort the recording before it starts.
#
# Steps:
#   1. Recreate the workspace directory at $TUTORIAL_WORKSPACE
#      (default: /tmp/tutorial_workspace).
#   2. Open a new Cursor window pointed at that workspace. Any existing
#      Cursor windows are left untouched.
#
# Environment variables:
#   TUTORIAL_WORKSPACE  Workspace directory (default: /tmp/tutorial_workspace)

set -euo pipefail

# Workspace path. Default uses a unique-per-second name so that
# `open -a Cursor` always creates a fresh window instead of reusing a stale
# one (Cursor reuses windows by path, which carries over stale tabs/state).
# Path also avoids underscores so cliclick (which has no key code for "_" on
# ABC layout) can type it. Override with TUTORIAL_WORKSPACE if needed.
WORKSPACE="${TUTORIAL_WORKSPACE:-/tmp/twsp/$(date +%H%M%S)}"

echo "[reset_cursor] Workspace: ${WORKSPACE}"
mkdir -p "${WORKSPACE}"

echo "[reset_cursor] Opening new Cursor window at ${WORKSPACE}..."
open -a "Cursor" "${WORKSPACE}"

sleep 3

# Persist the chosen path for downstream tools (smoke tests, recording).
echo "${WORKSPACE}" > /tmp/tutorial_recorder_workspace
echo "[reset_cursor] Saved path to /tmp/tutorial_recorder_workspace"

echo "[reset_cursor] Ready. (Existing Cursor windows were left untouched.)"
