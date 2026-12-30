# Handoff → локальный агент (профиль hermes `macos-mouse`)

Спека репозитория: `plans/handoff-macos-mouse-cron-beads.md` (этот файл). Статус: активная (после quality gate: Architect WATCH → Critic REJECT → критические правки внесены; повторный проход Critic — после первого реального прогона джоб).
Дата: 2026-12-30. Составлено в z.ai-чате по результатам проверки исходников и форков.
Документ самодостаточен относительно предыдущих handoff-файлов; незакрытые вопросы — §8, смежная норма — соседняя спека `plans/codex-desktop-discord-bot-and-keys.md`.

**Исполнители** (реестр): **z.ai-чат** — коммиты в репо через коннектор (спеки, гигиена контактов); **Codex Desktop** (= внешний агент on-my-codex.dev, веб-доступ в Discord + shell на Mac) — Discord-бот, api-keys, история git; **локальный Hermes `macos-mouse`** — cron-джобы, bd, файлы профиля (без самостоятельного push в main: GitHub-правки — через z.ai-чат или Codex Desktop). Пин beads 0.49.6 обязателен для любого исполнителя.

## 1. Контекст

- Объект: профиль Hermes `macos-mouse` на MacBook Pro 15" 2017 (`MacBookPro14,3`, i7-7700HQ, 16 GB, macOS 13.7.8), форк `iqdoctor/ClawGenius`, ветка `hermes/macos-mouse-adaptation` (перелита в main через PR #1), папка `hermes-macos-mouse/` (MAPPING, workspace-protocol, soul-persona, TOOLS, BOOTSTRAP, HEARTBEAT, IDENTITY, skills/macos-mouse).
- Модель назначения: «computer-admin» из `gaperton/ClawGenius` @ `15ccfde` — гомеостатический администратор машины: наблюдение → убеждения/гипотезы → рекомендации интентов (≤3), человек выбирает интент.
- Цепочка источников, проверенных 2026-12-30: исходники `NousResearch/hermes-agent` (модуль `cron/`, CLI `hermes_cli/subcommands/cron.py`), `steveyegge/beads` (README), оба форка ClawGenius, отчёт Hermes-агента.

## 2. Проверенный ответ: аналог HEARTBEAT.md в Hermes

Аналог — **подсистема `hermes cron`** (модули `cron/scheduler*.py`, CLI `hermes cron`). Это не «чтение файла по таймеру», а полноценный планировщик: промпт-джобы и скрипт-джобы, доставка результата, история прогонов, инциденты, догоняющие пропуски.

Ключевые возможности CLI (проверено по исходникам `subcommands/cron.py`):

- `hermes cron create <schedule> [prompt]` — расписания: `30m`, `every 2h`, `0 9 * * *` (+ `--timezone Europe/Moscow`).
- `--monitor-script <path>` — дешёвый скрипт-источник бежит каждый тик **до** агента; если вывод не изменился (hash) — агент вообще не запускается; изменился — в промпт агента влетает `MONITOR CHANGE DETECTED` diff.
- `--script` + `--no-agent` — «классический watchdog»: скрипт = вся джоба, агент не запускается вовсе; пустой stdout = тишина.
- `--deliver` — `origin`, `local`, `telegram`, `discord`, `signal`, `platform:chat_id`, `bot-chat[:profile]`, `room:<id>[@profile]`; `--failure-deliver` отдельно для аварий.
- `--continuity` — каждый прогон получает свой **предыдущий** вывод в промпт: дедупликация «что уже доложено» (LLM-зависимая, defeasible).
- `--notepad <job_id> get|set|list` — durable KV-память джобы, инжектится в промпт каждый прогон.
- `--workdir` — инжектит `AGENTS.md` из указанного каталога (механизм доставки политики в джобу).
- Прочее: `--skill`, `--model`/`--pin`/`--reasoning-effort`, `--catch-up on|off`, `--grace-minutes`, `--jitter-seconds`, `--repeat`, `--paused`; lifecycle: `pause/resume/run/cancel/remove`, `status`, `runs`, `incidents`, `doctor`, `tick`.

Следствие для форка: `HEARTBEAT.md` остаётся **файлом политики**; механика — cron-джоба. Термин «watchdog» далее не используем для агентной джобы (см. `homeostasis-watch`).

## 3. Проверенный ответ: beads и «регулярные задачи»

**⚠️ Версия закреплена: beads 0.49.6 — остаёмся на ней.** Это **процедурная норма**, а не механический лок: enforcement — проверка `bd --version` перед любой работой с beads (preflight-шаг в §6-3) и запрет апгрейдов (включая Dolt-бэкенд) без явного решения Валерия. Способ установки bd на машине зафиксировать в MEMORY.md при первой проверке (нужен для downgrade-пути, если версия разойдётся).

- beads (`steveyegge/beads`, CLI `bd`) — «distributed graph issue tracker for AI agents». Команды: `bd ready/create/update/dep/close`, `bd prime`, `bd remember`/`bd recall`, `bd setup codex`/`bd setup claude`, `bd init`; флаги `--due`/`--defer` принимают `+6h`, `tomorrow`, дату.
- **Нативных recurring/cron-задач в beads нет** (по README; перепроверяется `bd help`, §6-4) — повторность переносится на планировщик Hermes.
- Рабочая композиция: **пишет по расписанию Hermes, а не beads**. Cron-джоба запускает замер и делает `bd create`/`bd remember`. Запись в beads из джоб — явное исключение из правила «read-only по умолчанию» (§7): записи разрешены джобам по расписанию, удаления в beads — только по одобрению.
- Предостережение (t.me/gaperton_tech 1454–1456): memory-плагины с поиском на каждый ход добавляют ~4k токенов без дедупликации — записи в память: из джоб или по запросу, не плагином на каждый ход.

## 4. Решённые вопросы (утверждено Валерием 2026-12-30)

1. **SOUL.md — merge-запись**: базовый контракт Hermes (667 байт) + компактная гомеостаз-персона из `clawgenius-hermes/soul-persona.md`. Только через явное одобрение защитного prompt'а; дифф показать до записи.
2. **Heartbeat — паттерн `--monitor-script` + агент** (джоба 1 в §5 приведена к этому паттерну после гейта).
3. **Очистка — одобренные категории** (сначала размеры, потом удаления): Docker dangling/build cache; `npm cache clean --force`, `pip cache purge`; отчёты `~/macos-mouse-runs/` старше **N = 14 дней** (хранить последние 5 прогонов); leftovers `claude-exit`. **Запрещено**: swapfiles, snapshots, активные `.refresh-*`, `~/tools/codex`, пользовательские данные, публичные посты.
4. **strato-space — ветку адаптации не зеркалить**; остаётся чистым зеркалом upstream.
5. **Реструктуризация форка**: `hermes-macos-mouse/` → `agents/macos-mouse/` рядом с `agents/computer-admin/` (git mv). После mv обновить пути во всех текстах (README, MAPPING, спеки plans/) — правки путей (§6-6) выполняются **до** mv и перепроверяются после.
6. **Доставка — дуальная, Discord основной**: `--deliver room:<CHANNEL_ID>[@profile]`; Telegram — второй канал и `--failure-deliver`. **Зависимость**: CHANNEL_ID производится заданием Codex Desktop (§10-A); создание джоб 1–2 заблокировано до его появления.
7. **beads — процедурный пин 0.49.6** (см. §3).

## 5. Спеки cron-джоб к реализации

**Префлайт перед созданием любой джобы**: `hermes cron create --help` + `hermes cron notepad --help` — сверить флаги и форму notepad-команды с фактической версией Hermes.

Джоба 1 — `homeostasis-watch` (главная; приведена к утверждённому паттерну §4-№2):
```bash
# 1) policy-каталог: ~/.hermes/profiles/macos-mouse/policy/AGENTS.md
#    = quiet hours 23:00–08:00 (критичное — исключение), формат доклада
#    (наблюдение → влияние → ≤3 интентов), канон: HEARTBEAT.md = политика, notepad = текущие пороги.
# 2) monitor-скрипт ~/.hermes/scripts/macos-mouse-monitor.sh — контракт вывода:
#    ТОЛЬКО квантованные маркированные поля, без timestamp:
#      disk_data_free_pct=<int> swap_free_pct=<int> load_15m_bucket=<ok|warn|crit> mem_pressure_bucket=<low|norm|warn>
#    Гистерезис: тревога при disk<10 / swap_free<10, снятие при >=12.
#    Инвариант: байты вывода изменились ⇔ пересечена граница порога.
#    Сырые load avg / mem pressure в выводе ЗАПРЕЩЕНЫ (иначе hash-suppression мёртв).
hermes cron create "30m" \
  --name homeostasis-watch \
  --monitor-script "$HOME/.hermes/scripts/macos-mouse-monitor.sh" \
  --skill macos-mouse \
  --workdir "$HOME/.hermes/profiles/macos-mouse/policy" \
  --deliver room:<CHANNEL_ID> \
  --failure-deliver telegram \
  --timezone Europe/Moscow \
  --continuity
# пороги — в notepad, ключи совпадают с метками полей скрипта:
hermes cron notepad homeostasis-watch set disk_data_free_pct 10
hermes cron notepad homeostasis-watch set swap_free_pct 10
```
Примечания: `room:<CHANNEL_ID>` — форму (нужен ли `[@profile]`) решить по факту того, чей gateway держит C&C-комнату; `--failure-deliver telegram` активировать только после провижининга Telegram-транспорта (§6-14); создание джобы заблокировано до появления CHANNEL_ID (§4-№6).

Джоба 2 (опционально) — `beads-daily`:
```bash
hermes cron create "0 21 * * *" \
  --name beads-daily \
  --workdir /Users/vp \
  --prompt "Свести наблюдения дня: если пороги нарушались — bd create (obs, due +7d); стабильные факты — bd remember; закрыть разрешившиеся issues (vp-j2v и связанные). Не хранить секреты." \
  --deliver room:<CHANNEL_ID>
```
(Время 21:00 черновое. Содержимое `AGENTS.md` в `/Users/vp` не задано — при первом прогоне проверить, что инжектится разумный контекст, иначе убрать `--workdir`.)

Джоба 3 (опционально) — дубль digest в Telegram (личка): расписание и текст — после провижининга Telegram-транспорта.

## 6. Задачи для исполнителей

1. **[Hermes]** `hermes cron status` / `doctor` / `tick` на профиле; подтвердить живость планировщика.
2. **[Hermes]** Monitor-скрипт: реализовать контракт вывода из §5 (квантование, гистерезис, инвариант; без timestamp).
3. **[Hermes]** Preflight beads: `bd --version` → **0.49.6** (норма-пин §3, §4-№7); при расхождении — выровнять на 0.49.6, апгрейд не делать; способ установки bd записать в MEMORY.md; `bd help` на предмет schedule/repeat.
4. **[Hermes]** Draft merge-диффа SOUL.md (контракт + персона ≤ ~120 строк), показать Валерию, запись только после одобрения.
5. **[Hermes]** Очистка: по категориям из **§4-№3** показать размеры и команды; исполнить только одобренные.
6. **[Hermes]** Обновить MAPPING.md и HEARTBEAT.md: раздел про hermes cron (monitor-script, continuity, notepad, deliver, workdir-политика) и композицию beads+cron. Правки путей `hermes-macos-mouse/` → `agents/macos-mouse/` — до и после git mv (§6-7).
7. **[z.ai / Codex Desktop]** Реструктуризация (решение №5): `git mv hermes-macos-mouse agents/macos-mouse` на main, обновить пути в корневом README, README папки, MAPPING.md и текстах plans/; профиль стартует.
8. **Закрыто**: пост gaperton о PR #1 / ClawGenius в t.me-архиве не найден (~203 сообщения).
9. **[z.ai]** Проверка версии Hermes (v1.1.2 от 2026-12-28; `hermes update` при необходимости; сверка флагов cron после апдейта; примечания v1.2.0 перечитать).
10. ✅ Вспомогательные скиллы выложены (78884e8); перепроверить побайтное совпадение после свежего pull.
11. **[z.ai]** Согласовать README: формулировки public/private и branch/main (main несёт профильные файлы с личными данными по явному разрешению Валерия; контакты в репо — только Telegram).
12. ✅ **[z.ai]** Гигиена контактов, рабочее дерево: USER.md вычищен (33f0a52); телефон, попавший в тексты plans/*.md при публикации спек, замаскирован отдельным коммитом гигиены (см. §12). Полные варианты строки исполнитель извлекает из истории (`git show de6de12 -- hermes-macos-mouse/memories/USER.md`, `git log -S`); в текстах спек номер маскирован.
13. **[Codex Desktop]** История git: телефон и email в `de6de12`, `f3122a8`, `78884e8` (33f0a52 убрал из USER.md и то, и другое); также телефон заходил в plans-коммиты (замаскирован в HEAD). Переписывание — runbook `plans/codex-desktop-discord-bot-and-keys.md`, раздел D (обновлён по гейту; только по явному «да» Валерия; порядок — §12).
14. **[Codex Desktop]** Провижининг Telegram-транспорта Hermes: бот + token (файл в `~/.config/secrets/`) + chat_id → активировать `--failure-deliver telegram`.
15. **[Валерий]** Telegram @handle для USER.md (`@<HANDLE-TO-FILL>`); коммитит z.ai-чат по его слову.

## 7. Границы безопасности (не менялись)

- Read-only по умолчанию; удаления — trash, не `rm`, только одобренные категории. Исключение: записи в beads из расписанных джоб (§3).
- Внешние действия — только по явному одобрению; никакого молчаливого поллинга внешних сервисов.
- Секреты не хранить в beads/памяти/содержимом джоб/репо; приватное не утекает в group-чаты.
- Контакты в публичном форке — **только Telegram**; телефоны/почты в текстах — маскированные.
- SOUL.md — защищённый файл: запись только через approval, без обхода.
- Обновления инструментов — только с явного одобрения: **beads 0.49.6** (§3); hermes — по §6-9 со сверкой флагов cron.

## 8. Открытые вопросы к Валерию

- Каденс 30m — ок? Нужен ли второй, дневной digest? (доставка решена: Discord C&C основной + Telegram)
- Telegram @handle для USER.md (§6-15).
- Чей gateway держит C&C-комнату (профиль macos-mouse или кросс-машинный) → форма `room:<id>[@profile]`.

## 9. Актуальное состояние форка и скиллов (2026-12-30)

- **main `iqdoctor/ClawGenius` @ 2120de5** (после PR #1) + коммит гигиены маскировки телефона в plans/: ea86d7ce — merge адаптации; de6de12 — синк 16 файлов; f3122a8 — документация скилла; 78884e8 — вспомогательные скиллы; **33f0a52** — вычистка контактов из USER.md; a449a98 / 736593a→PR#1→2120de5 — спеки plans/. Ветка адаптации перелита и может быть удалена.
- **Скилл macos-mouse**: в репо `hermes-macos-mouse/skills/macos-mouse/`; на машине `/Users/vp/.hermes/profiles/macos-mouse/skills/macos-mouse/`. Доступен только профилю macos-mouse (default, edm, geo, key, nikita, school — нет); копия в репо профили сама не меняет.
- **Вспомогательные скиллы** (78884e8): `openclaw-repo-to-hermes` (`~/.hermes/skills/migration/…`, ref file-mapping.md), `macos-performance-diagnostics` (`~/.hermes/skills/devops/…`, ref cleanup-targets.md); глобальные, профили default/edm/geo/nikita; вне — key, school, macos-mouse.
- Ограничения: SOUL.md профиля остался системным, персона аддитивная (merge-запись — §6-4). Окно 27 Orca — статусный shell: агенту писать в чат-окно macos-mouse.

## 10. Отдельное задание: Codex Desktop (Discord-бот + api-keys + история)

Полный документ: **`plans/codex-desktop-discord-bot-and-keys.md`** — соседняя спека (обновлена по вердикту гейта: email в правилах D, инвентарь refs, shim api-keys, freeze-порядок, подключение токена к шлюзу Hermes). Кратко:

- **A. Discord-бот** (`hermes-cc`): APP, интенты, инвайт в C&C, CHANNEL_ID/GUILD_ID → cron-джобы; токен → `~/.config/secrets/discord/hermes-cc-token` (chmod 600); **+ шаг подключения пути токена к конфигу Discord-доставки Hermes и e2e-проверка `hermes cron tick`**.
- **B. Аудит ключей**: инвентарь `~/.config/zsh/api-keys.zsh` + где хранит ключи little-gajae; в отчётах только имена и пути.
- **C. Рефакторинг api-keys.zsh**: бэкап вне git (chmod 600, с политикой удаления через 30 дней); **каждая исходная env-переменная сохраняется: `export <ORIGINAL_VAR>="$(read_secret "$secret_file_…")"`** — удаление exports недопустимо; список потребителей фиксируется из аудита B до рефакторинга и служит чек-листом smoke-тестов.
- **D. История форка**: runbook (обновлён): правила замены — телефон (все варианты) **и email** (значения — из `git show 33f0a52` / `git log -S`, в спеке маскированы); `--replace-message` для commit messages; верификация по всем вариантам + `--grep`; инвентарь `git ls-remote` (включая ветку `copilot/create-empty-npx-script`) до клона; force-push всех переписанных refs без `|| true`; полный список старых SHA для Support; freeze-координация (§12).
- Разделение работ: см. реестр исполнителей в шапке и §12.

## 11. Проверка новых версий (2026-12-30)

- **gaperton/ClawGenius**: коммитов после `15ccfde` нет — форк актуален (на дату проверки).
- **hermes-agent v1.1.2** (2026-12-28; + canary 29.12): group chats across machines (под C&C); review dialog + дифф на карточках одобрения (под merge SOUL.md); speedups; известная проблема browser-версии — фикс в следующем релизе; полные notes — в v1.2.0 (тогда перечитать §11).
- **Telegram Bot API**: 10.0 (2026-05-08) — боты видят certain messages других ботов в группах; 10.5 (2026-11-22) — `setMySettings` (в т.ч. privacy mode самим ботом). Вывод: читаемость «бот–бот» в Telegram появилась частично; **дополнительный аргумент в пользу принятого решения** Discord-основной (само решение одобрено до свидетельства, §4-№6).

## 12. Глобальный порядок исполнения (вердикт Critic, обязателен)

Три исполнителя пишут в один main — без этого порядка правки resurrect-нут старую историю:

1. **Контентные коммиты в main** — все сразу: маскировка телефона в plans/ (сделана), git mv + пути (§6-7), README public/private (§6-11), `@<HANDLE-TO-FILL>` (§6-15), CHANNEL_ID в спеки (после Codex Desktop §A).
2. **FREEZE main**: никто не пушит (z.ai-чат и Codex Desktop приостанавливают коммиты).
3. **Раздел D** (Codex Desktop): filter-repo + force-push **всех** переписанных refs по runbook.
4. **Пересоздание клонов** во всех средах (Mac, песочница) ДО любых следующих коммитов.
5. **Дальше** — cron-джобы и всё, зависящее от CHANNEL_ID.

До шага 3 телефон/email остаются в истории main — это известно и принято; в HEAD тексты маскированы.
