---
name: youtube-transcript-downloader
description: "Use when the user wants to extract YouTube subtitles/transcripts without external API keys. Runs a local Python script via `uv`. Supports video URLs, short URLs, video IDs, optional timestamps. No API key required — uses youtube-transcript-api library."
user-invocable: true
compatibility: Requires Python 3.10+ and `uv` installed. Dependencies are auto-managed via inline script metadata (uv run --script).
metadata: {"emoji":"📝","category":"media","tags":["youtube","transcript","subtitle","download","local","no-api-key"]}
---

# YouTube Transcript Downloader

Extract subtitles/transcripts from YouTube videos using a local Python script. No API key required.

## Setup

### Prerequisites

- Python 3.10+
- `uv` — [installed](https://docs.astral.sh/uv/getting-started/installation/)

### Script Location

The downloader script lives at:
```
script/source/youtube_subtitle_downloader_gist.py
```

Dependencies (`youtube-transcript-api>=1.0.0`) are declared inline and auto-installed by `uv run --script` on first use.

## How to Use

### Default: auto-save to file

By default, the transcript is saved to `raw/yt-<video-id>.md`. The wrapper finds the nearest `raw/` directory by walking up from the current working directory, or creates one if none exists.

```bash
bash "$SKILL_DIR/download.sh" "https://youtu.be/CEvIs9y1uog"
# → Saved: raw/yt-CEvIs9y1uog.md
```

### With timestamps

```bash
bash "$SKILL_DIR/download.sh" "https://youtu.be/CEvIs9y1uog" --timestamps
```

### Custom output path

```bash
bash "$SKILL_DIR/download.sh" "https://youtu.be/CEvIs9y1uog" -o /tmp/my-transcript.md
```

### Short forms

All URL formats work — full URL, short URL, or video ID only:

```bash
bash "$SKILL_DIR/download.sh" "CEvIs9y1uog" --timestamps
bash "$SKILL_DIR/download.sh" "https://www.youtube.com/watch?v=CEvIs9y1uog" -o custom/path.md
```

## CLI Reference

```
bash "$SKILL_DIR/download.sh" <video_id_or_url> [--timestamps] [-o output_path]

Positional:
  video                YouTube video URL or video ID

Options:
  --timestamps, -t     Include timestamps in output ([MM:SS] or [HH:MM:SS] format)
  -o, --output <path>  Save to specific file path. Default: raw/yt-<video-id>.md
```

## Error Cases

| Error | Cause |
|-------|-------|
| Could not extract video ID | Malformed URL or invalid ID |
| No transcript available | Video has no captions |
| Transcripts disabled | Creator disabled subtitles |
| Network/HTTP error | Connectivity or rate limit issue |

## Ingesting into Knowledge Base

After downloading the transcript:
1. Read the output from the saved file
2. Summarize or store the content as needed
3. Write it to the appropriate knowledge base file in this project
