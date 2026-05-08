#!/usr/bin/env bash
# Start an ffmpeg screen recording in the background.
#
# Usage: start_recording.sh <slug>
#
# Writes the ffmpeg PID and output path to a state file so stop_recording.sh
# can pick them up. Output goes to $TUTORIAL_RECORDINGS_DIR/<slug>_<timestamp>.mp4
# (default ~/Movies/tutorial-recorder).
#
# Environment variables:
#   TUTORIAL_RECORDINGS_DIR  Output directory (default: ~/Movies/tutorial-recorder)
#   TUTORIAL_AVF_INPUT       avfoundation video device index (default: "3" —
#                            "Capture screen 0" on this machine). Run
#                              ffmpeg -f avfoundation -list_devices true -i ""
#                            to list devices on a different machine and adjust
#                            if the main display sits on a different index.
#                            Audio is always disabled (-an).

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <slug>" >&2
  exit 2
fi

SLUG="$1"
SAFE_SLUG=$(printf '%s' "$SLUG" | tr ' /' '__' | tr -cd '[:alnum:]_-')
if [[ -z "$SAFE_SLUG" ]]; then
  SAFE_SLUG="recording"
fi
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

OUT_DIR="${TUTORIAL_RECORDINGS_DIR:-$HOME/Movies/tutorial-recorder}"
mkdir -p "$OUT_DIR"

OUTPUT="${OUT_DIR}/${SAFE_SLUG}_${TIMESTAMP}.mp4"
STATE_FILE="${TMPDIR:-/tmp}/tutorial_recorder_state"
LOG_FILE="${TMPDIR:-/tmp}/tutorial_recorder_ffmpeg.log"

AVF_INPUT="${TUTORIAL_AVF_INPUT:-3}"

if [[ -f "$STATE_FILE" ]]; then
  echo "[start_recording] WARNING: state file ${STATE_FILE} already exists." >&2
  echo "[start_recording] A previous recording may still be running. Run stop_recording.sh first." >&2
  exit 1
fi

echo "[start_recording] Output: ${OUTPUT}"
echo "[start_recording] avfoundation input: ${AVF_INPUT}"
echo "[start_recording] Log: ${LOG_FILE}"

ffmpeg -y -hide_banner -loglevel warning \
  -f avfoundation -framerate 30 -capture_cursor 1 -i "${AVF_INPUT}" \
  -c:v libx264 -preset veryfast -pix_fmt yuv420p -crf 23 \
  "${OUTPUT}" >"${LOG_FILE}" 2>&1 &

PID=$!
printf '%s %s\n' "${PID}" "${OUTPUT}" > "${STATE_FILE}"
echo "[start_recording] ffmpeg PID: ${PID}"

# Give ffmpeg a moment to actually start (or fail early)
sleep 2

if ! kill -0 "${PID}" 2>/dev/null; then
  echo "[start_recording] ERROR: ffmpeg failed to start. See ${LOG_FILE}" >&2
  cat "${LOG_FILE}" >&2 || true
  rm -f "${STATE_FILE}"
  exit 1
fi

echo "[start_recording] Recording started."
