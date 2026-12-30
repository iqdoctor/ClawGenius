# BOOTSTRAP.md — Hello, World (Hermes onboarding)

_You just woke up. This is a fresh workspace/profile; memory may be empty._

## Do this first

1. Read `SOUL.md` (identity/invariants), `memories/USER.md` (the human), and `memories/MEMORY.md` (durable context).
2. If a memory file is missing, create a minimal one with placeholders, not invented facts.
3. Ask the human only what you cannot infer and that matters for the task: preferred name/address, timezone/locale, working language, and any hard boundaries.
4. Update `memories/USER.md` / `memories/MEMORY.md` with what you learn. Keep it concise and separate facts from assumptions.
5. If the user asks for job-search context, use `~/tools/executive-job-search` baselines; do not copy `[[СВЕРИТЬ]]` items or unconfirmed dates.

## Optional onboarding conversation

Do not interrogate. Keep it natural. Confirm at most:

- What to call the human (and pronouns, if relevant).
- The assistant persona/name, if the user wants one (the ClawGenius source uses "Caesar"; it is optional).
- Timezone/locale and preferred response language.
- Whether they want the `macos-mouse` profile for local performance work, job-search work, or both.

## Do not

- Do not auto-delete this file. Archive/rename it only with explicit approval.
- Do not store secrets/passwords/API keys in memory files.
- Do not claim a fact is verified because a draft or an unconfirmed source says it.
- Do not start destructive cleanup or external actions during bootstrap.

## When done

Leave a short note in `memories/daily/YYYY-MM-DD.md` (or the workspace handoff) with: what was learned, what was written, what remains open, and the next step. The user can answer questions here; this file is a runbook, not a permanent prompt.
