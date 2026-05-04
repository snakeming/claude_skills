#!/usr/bin/env bash
# Wrapper: downloads YouTube transcript and saves to file.
# Usage: download.sh <url|id> [--timestamps] [-o output_path]
#
# If no -o is given, saves to raw/yt-<video-id>.md or uses the video title.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOWNLOADER="${SCRIPT_DIR}/script/source/youtube_subtitle_downloader_gist.py"

# Parse arguments
VIDEO=""
TIMESTAMP_FLAG=""
OUTPUT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--timestamps)
      TIMESTAMP_FLAG="--timestamps"
      shift
      ;;
    -o|--output)
      OUTPUT="$2"
      shift 2
      ;;
    *)
      if [[ -z "$VIDEO" ]]; then
        VIDEO="$1"
      fi
      shift
      ;;
  esac
done

if [[ -z "$VIDEO" ]]; then
  echo "Usage: $0 <url|video-id> [--timestamps] [-o output_path]"
  exit 1
fi

# Extract video ID for fallback
VIDEO_ID="$VIDEO"
VIDEO_ID="${VIDEO_ID##*/v=}"
VIDEO_ID="${VIDEO_ID%%&*}"
VIDEO_ID="${VIDEO_ID##*/}"
VIDEO_ID="${VIDEO_ID%%\?*}"

# If no output path given, resolve default
if [[ -z "$OUTPUT" ]]; then
  # Try to get video title for a meaningful filename
  TITLE=$(uv run "$DOWNLOADER" "$VIDEO" --title 2>/dev/null || true)
  if [[ -n "$TITLE" ]]; then
    # Sanitize: remove slashes, collapse spaces, truncate
    SAFE_TITLE=$(echo "$TITLE" | sed 's/[<>:"\/\\|?*]//g' | tr -s '[:space:]' '-' | cut -c1-80 | sed 's/-$//')
    BASENAME="yt-${SAFE_TITLE}.md"
  else
    BASENAME="yt-${VIDEO_ID}.md"
  fi

  # Find nearest raw/ directory by walking up from cwd
  DIR="$(pwd)"
  while [[ "$DIR" != "/" ]]; do
    if [[ -d "$DIR/raw" ]]; then
      OUTPUT="$DIR/raw/$BASENAME"
      break
    fi
    DIR="$(dirname "$DIR")"
  done

  # Fallback: create raw/ in cwd
  if [[ -z "$OUTPUT" ]]; then
    mkdir -p raw
    OUTPUT="raw/$BASENAME"
  fi
fi

uv run "$DOWNLOADER" "$VIDEO" $TIMESTAMP_FLAG > "$OUTPUT"
echo "Saved: $OUTPUT"
