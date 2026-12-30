---
name: openclaw-repo-to-hermes
description: "Adapt an OpenClaw agent repo into a Hermes profile."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [macos, linux, windows]
metadata:
  hermes:
    tags: [Migration, OpenClaw, Hermes, AgentRepo, Fork, Adaptation]
---

# OpenClaw agent repo -> Hermes profile

Use this when the source is a repo containing an agent profile such as `agents/<name>/{AGENTS,BOOTSTRAP,HEARTBEAT,IDENTITY,MEMORY,SOUL,TOOLS,USER}.md` (e.g. ClawGenius), or a local copy of one. Do not use the OpenClaw import helper for this: it expects an installed `~/.openclaw` home, not a repo.

## When to Use

- The source is a GitHub repo/local copy with an agent profile (`agents/<name>/*.md`), not an installed `~/.openclaw` home.
- You need to adapt its operating contract, persona, memory, bootstrap, heartbeat, identity, tools, or user profile to Hermes without the OpenClaw importer.
- You are branching a repo to carry the adaptation and want to verify it before claiming success.

## Preflight

1. Inspect the repo without changing it:
   - `gh api repos/{owner}/{repo}` — confirm `fork`, `parent`, `source`, `default_branch`, visibility.
   - `git ls-remote` / `git fetch upstream` — record the upstream head and branch names.
   - If the user already has a fork under their account, use it; do not create a duplicate fork. If the fork is stale, sync `main` before branching.
2. Clone the user's fork. Use a topic branch by default, but honor an explicit target such as `main`: fetch and verify the target is not diverged, then commit to the requested branch without force-pushing or rewriting history. Do not silently substitute a branch or PR for an explicit main request.
3. Identify the source profile and its files. Do not assume every file exists; map only what is present.

## Procedure

1. **Preserve the operating contract.** Extract the source's authority order, safety rules, intent model, and first-run protocol. Keep the human's authority over intents and destructive/external actions. Do not import OpenClaw-only commands, gateways, adapters, or polling loops.
2. **Map files explicitly.** Use `references/file-mapping.md` for the full table. Key rules:
   - `SOUL.md` → profile `SOUL.md` (core contract; may be protected) plus a separate persona file if the source persona is additive. Do not claim you overwrote a protected file.
   - `AGENTS.md` → a workspace protocol file or a user-explicitly created `AGENTS.md`; Hermes loads `AGENTS.md` from the CWD, not from the profile automatically.
   - `BOOTSTRAP.md` → an onboarding runbook that updates `memories/USER.md`/`MEMORY.md`; do not auto-delete the bootstrap.
   - `HEARTBEAT.md` → a cron/periodic-check policy; Hermes does not poll the file automatically.
   - `IDENTITY.md` → actual host facts (model, CPU, RAM, OS, storage), not the source machine's facts.
   - `MEMORY.md`/`USER.md` → profile `memories/`; keep daily notes separate.
   - `TOOLS.md` → actual hardware/tool inventory.
   - `package.json`/npm launcher/bin → drop unless the user wants a distributable CLI; Hermes runs via `hermes -p <profile>`.
3. **Separate runtime from persona.** Hermes primitives are sessions, skills, cron jobs, memory files, plugins/tools, and an optional gateway. If the source uses a heartbeat/reply token, map it to an explicit cron job or scheduled skill; do not invent an OpenClaw command. If the source uses a gateway adapter, leave it out unless the user asks for that runtime.
4. **Keep the runtime and repository export distinct.** Update the live Hermes profile files as appropriate; the repository is not automatically the runtime. If the user requests an exact profile mirror, copy each named live file byte-for-byte into a clearly namespaced subtree; do not shorten, summarize, reformat, or silently rename its contents. Keep source OpenClaw files unchanged unless asked. Verify every included file by hash against the live profile before and after publication.
5. **Protect public content.** A public fork is not a private memory store. Default to keeping full contact details, private job-search data, and personal identifiers in the private profile and publish only a sanitized summary. Publish exact personal/profile files only after the user explicitly authorizes those files on that public destination; then preserve the requested bytes without summarizing. Never publish credentials, tokens, or private keys, even when exact mirroring is requested. Verify repository visibility and scan the export before push; report scan scope and findings without claiming that a pattern scan proves no leak.
6. **Verify before claiming success.**
   - `git ls-remote` or `gh api repos/{owner}/{repo}/branches/<branch>` shows the commit.
   - Run a one-shot profile prompt and confirm it loads the intended memory/skill. If provider auth fails, re-login or choose a working provider; an auth failure is not proof the profile content is wrong.
   - Before asking the user to answer in a tmux pane, verify that the pane is running an interactive Hermes chat for the target profile. A status shell or pane merely named for a profile does not receive agent messages; use the active chat or start the documented interactive profile command there.
   - If the branch is only local, say so; do not describe it as pushed.
7. **Record the result.** Note the source commit, branch, files mapped, what was not transferred, and any open questions. Update Beads or the workspace handoff if the session uses one.

## Pitfalls

- Do not run the import helper against a repo; it will look for `~/.openclaw` and misreport.
- Do not create a second fork when one already exists; check `parent`/`source` first.
- Do not rewrite `main` on the user's fork for an adaptation; use a branch unless explicitly asked.
- Do not overwrite a protected `SOUL.md`/`AGENTS.md` and claim success; use a persona/workspace-protocol file and say what was protected.
- Do not auto-delete `BOOTSTRAP.md`; make onboarding reversible.
- Do not treat an auth failure as a content bug; re-login or switch provider, then re-test.
- For public repositories, sanitize personal data by default; publish exact personal files only with explicit user authorization for that repository, while never publishing credentials.
- When exact profile mirroring is requested, hash-check every exported file against the live profile; a semantic diff is not enough to prove the copy is complete.

## References

- `references/file-mapping.md` — file-by-file OpenClaw agent repo → Hermes mapping and runtime notes.
