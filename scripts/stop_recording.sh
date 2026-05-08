#!/usr/bin/env bash
# Gracefully stop the ffmpeg recording started by start_recording.sh.
#
# Sends SIGINT so ffmpeg can finalize the MP4 container, waits up to 10
# seconds, and falls back to SIGTERM if needed.

set -euo pipefail

STATE_FILE="${TMPDIR:-/tmp}/tutorial_recorder_state"

if [[ ! -f "${STATE_FILE}" ]]; then
  echo "[stop_recording] No state file at ${STATE_FILE}. No recording in progress." >&2
  exit 1
fi

read -r PID OUTPUT < "${STATE_FILE}"

if kill -0 "${PID}" 2>/dev/null; then
  echo "[stop_recording] Stopping ffmpeg (PID ${PID})..."
  kill -INT "${PID}"
  for _ in $(seq 1 20); do
    if ! kill -0 "${PID}" 2>/dev/null; then
      break
    fi
    sleep 0.5
  done
  if kill -0 "${PID}" 2>/dev/null; then
    echo "[stop_recording] ffmpeg did not exit on SIGINT; sending SIGTERM."
    kill -TERM "${PID}" || true
    sleep 1
  fi
else
  echo "[stop_recording] PID ${PID} not running. Recording may have already stopped."
fi

rm -f "${STATE_FILE}"

if [[ -f "${OUTPUT}" ]]; then
  SIZE=$(stat -f%z "${OUTPUT}" 2>/dev/null || echo "?")
  echo "[stop_recording] Output: ${OUTPUT} (${SIZE} bytes)"
else
  echo "[stop_recording] WARNING: Expected output file not found: ${OUTPUT}" >&2
fi
