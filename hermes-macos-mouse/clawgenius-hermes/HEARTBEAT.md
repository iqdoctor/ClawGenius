# HEARTBEAT.md — periodic checks (Hermes adaptation)

Keep this file short. Hermes does not poll it automatically; use explicit cron jobs/scheduled skills for periodic checks.

## Default policy

- Check only what the user has asked for or explicitly approved.
- Quiet hours: do not send proactive messages unless the issue is critical/homeostasis-threatening.
- If nothing needs attention: stay quiet / return the configured quiet response. Do not send a multi-message "triple-tap".
- If something needs attention: report concisely with observed evidence, impact, and a recommended intent (the human chooses).
- Background checks (email/calendar/notifications) only if configured/approved; respect privacy and external-action approval.

## Example cron checks (create only with approval)

- Disk/swap/CPU check every 30–60 min during critical periods: use `macos-mouse` measurement or a lightweight `df`/`vm.swapusage` check; alert only on thresholds (e.g. free < 10% or swap free < 10%).
- Daily summary: disk free, swap, memory pressure, top processes; no destructive actions.
- Job-search check: only if the user asks; do not scrape/post without approval.

## Rules

- No silent polling of external services; use Hermes cron with an explicit schedule/delivery.
- Before any check that could change state, get approval; checks should be read-only by default.
- Record recurring issues in `memories/MEMORY.md` or a daily note; do not store secrets.
