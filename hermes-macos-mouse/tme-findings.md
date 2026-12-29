# t.me/gaperton_tech — findings for the ClawGenius / OpenClaw question

Source: public Telegram web archive `https://t.me/s/gaperton_tech` (channel "Gaperton's Tech Corner", 424 subscribers per the page). Retrieved 2026-12-30.

## What was searched

Text of the accessible message history for: `ClawGenius`, `claw genius`, `openclaw`, `OpenClaw`, `claw`, `PR #1`, `pull/1`, `agent`, `Hermes`, `GitHub`. The archive was paginated from the newest messages back through the available history (IDs ~1416–1639; ~203 messages).

## Result

**No message in the accessible text history mentions ClawGenius or the GitHub PR `gaperton/openclaw/pull/1`.** There is no post linking that repository or that PR. The channel discusses Hermes/OpenClaw generally and other tools/models.

Closest relevant posts:

- **1454–1456 — Hermes memory plugins / OpenClaw comparison.** gaperton reports that agent-memory plugins (Hermes and OpenClaw) run a memory search every turn and attach ~4000 tokens to every comment without deduplication; an UPDATE says OpenClaw does the same, and he is working on a dedup plugin; warns about Hindsight. This is the most direct "gaperton agent / Hermes vs OpenClaw" discussion in the history.
- **1567 — Harness-Bench.** Agent benchmark comparison naming Hermes, OpenClaw, OpenCode, Claude Code, Codex; gap ~1 percentage point, privacy/price differentiate them.
- **1588 — Claude exit / cleanup.** Recommends `github.com/0xSero/claude-exit` to purge Anthropic-related stuff; says he tasked a Hermes agent (Qwen4-35B) with reviewing and running the cleanup, and that the agent found the code did not remove everything.
- **1510 / 1514 — sift-fetch.** gaperton's Hermes WebFetch plugin as a free/better Firecrawl replacement; GPU-dependent; version 0.3.0 notes.
- **1502 — web search quality.** Why quality search matters for a model's post-training knowledge; WebExtract/search discussion.

## About the PR and the repo

- `gaperton/openclaw` PR #1 is titled "docs: clarify AGENTS.md template precedence", authored by `iqdoctor` (Valeriy Pavlovich), state MERGED, 1 file changed (`docs/reference/templates/AGENTS.md`), +9/−7. It clarifies: BOOTSTRAP.md runs before anything else on first run; quiet hours 23:00–08:00 except critical homeostasis-threatening news; safe read-only external actions and voice generation; follow explicit workspace instructions (e.g. first-run cleanup). This is directly relevant to the ClawGenius/BOOTSTRAP adaptation.
- `gaperton/ClawGenius` is a small OpenClaw agent-family repo (`agents/computer-admin` with the eight MD files). It is not described in the channel text history.

## Limitations

- The web archive exposes text; media-only posts (photos/videos/files) may contain a ClawGenius/PR post without matching text. Media/captions were not exhaustively inspected or vision-checked.
- The channel history available through the archive may be older/newer than the full Telegram history; if the user has a specific post link/date, provide it and it can be fetched directly.
- Absence of text evidence is not proof that no such post exists; it means it is not in the accessible text archive.

## Use

For the adaptation, rely on the actual `gaperton/ClawGenius` files and the merged PR #1 diff, not on a channel post. The t.me material is context: gaperton's public stance is that Hermes/OpenClaw memory plugins need deduplication and that Hermes agents can do local cleanup/audits.
