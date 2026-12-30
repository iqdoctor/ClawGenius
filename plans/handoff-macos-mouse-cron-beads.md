# Handoff → локальный агент (профиль hermes `macos-mouse`)

Спека репозитория: `plans/handoff-macos-mouse-cron-beads.md` (этот файл). Статус: активная.
Дата: 2026-12-30. Составлено в z.ai-чате по результатам проверки исходников и форков.
Документ самодостаточный: предыдущих handoff-файлов в этом окружении не найдено (архив прошлых чатов пуст), всё сведено здесь.

**Исполнитель**: планируется передача внешнему агенту (**on-my-codex.dev**). Задачи делятся на (а) машинно-локальные — cron, bd, hermes, файлы профиля на Mac (нужен доступ к машине), и (б) GitHub-задачи — форк `iqdoctor/ClawGenius` (нужен push-доступ). Пин beads 0.49.6 обязателен для любого исполнителя.

## 1. Контекст

- Объект: профиль Hermes `macos-mouse` на MacBook Pro 15" 2017 (`MacBookPro14,3`, i7-7700HQ, 16 GB, macOS 13.7.8), форк `iqdoctor/ClawGenius`, ветка `hermes/macos-mouse-adaptation` @ `8fdef28`, папка `hermes-macos-mouse/` (MAPPING, workspace-protocol, soul-persona, TOOLS, BOOTSTRAP, HEARTBEAT, IDENTITY, skills/macos-mouse).
- Модель назначения: «computer-admin» из `gaperton/ClawGenius` @ `15ccfde` — гомеостатический администратор машины: наблюдение → убеждения/гипотезы → рекомендации интентов (≤3), человек выбирает интент.
- Цепочка источников, которые я проверил сегодня: исходники `NousResearch/hermes-agent` (модуль `cron/`, CLI `hermes_cli/subcommands/cron.py`), `steveyegge/beads` (README), оба форка ClawGenius, отчёт Hermes-агента от 2026-12-30.

## 2. Проверенный ответ: аналог HEARTBEAT.md в Hermes

Аналог — **подсистема `hermes cron`** (модули `cron/scheduler*.py`, CLI `hermes cron`). Это не «чтение файла по таймеру», а полноценный планировщик: промпт-джобы и скрипт-джобы, доставка результата, история прогонов, инциденты, догоняющие пропуски.

Ключевые возможности CLI (проверено по исходникам `subcommands/cron.py`):

- `hermes cron create <schedule> [prompt]` — расписания: `30m`, `every 2h`, `0 9 * * *` (+ `--timezone Europe/Moscow`).
- `--monitor-script <path>` — дешёвый скрипт-источник бежит каждый тик **до** агента; если вывод не изменился (hash) — агент вообще не запускается; изменился — в промпт агента влетает `MONITOR CHANGE DETECTED` diff. Требование: вывод скрипта должен быть стабильным по байтам, без timestamp'ов.
- `--script` + `--no-agent` — «классический watchdog» (диск-алерты и т.п.): скрипт = вся джоба, stdout доставляется, пустой stdout = тишина, LLM не тратится.
- `--deliver` — `origin`, `local`, `telegram`, `discord`, `signal`, `platform:chat_id`, `bot-chat[:profile]`, `room:<id>[@profile]`; `--failure-deliver` отдельно для аварий.
- `--continuity` — каждый прогон получает свой **предыдущий** вывод в промпт: дедупликация «что уже доложено».
- `--notepad <job_id> get|set|list` — durable KV-память джобы, инжектится в промпт каждый прогон (для порогов/состояния).
- `--workdir` — инжектит `AGENTS.md` из указанного каталога (туда можно положить политику в стиле HEARTBEAT.md).
- Прочее: `--skill` (attach skill), `--model`/`--pin`/`--reasoning-effort`, `--catch-up on|off`, `--grace-minutes`, `--jitter-seconds`, `--repeat`, `--paused`; lifecycle: `pause/resume/run/cancel/remove`, `status`, `runs`, `incidents`, `doctor`, `tick`.

Следствие для форка: `HEARTBEAT.md` остаётся **файлом политики** (что проверять, пороги, quiet hours), механикой же становится cron-джоба, которая либо читает этот файл в промпте, либо берёт пороги из notepad. В MAPPING.md стоит дописать: monitor-script/continuity/notepad.

## 3. Проверенный ответ: beads и «регулярные задачи»

**⚠️ Версия закреплена: beads 0.49.6 — остаёмся на ней.** Не апгрейдить (включая переход на Dolt-бэкенд) без явного решения Валерия; `bd --version` должен возвращать 0.49.6.

- beads (`steveyegge/beads`, CLI `bd`) — «distributed graph issue tracker for AI agents, powered by Dolt». Команды: `bd ready/create/update/dep/close`, `bd prime`, `bd remember`/`bd recall`, `bd setup codex`/`bd setup claude` (ставит хуки), `bd init` обновляет AGENTS.md; флаги `--due`/`--defer` принимают `+6h`, `tomorrow`, дату.
- **Нативных recurring/cron-задач в beads нет** — ближайшее это `--due`/`--defer`, но нет повторов/интервалов. (В хэнде: локально проверить `bd --version` и режим хранилища: legacy `issues.jsonl` в `~/.beads` или Dolt — от этого зависит апгрейд-путь.)
- Рабочая композиция: **пишет по расписанию Hermes, а не beads**. Cron-джоба (или `--no-agent` скрипт) по таймеру запускает замер и делает `bd create`/`bd remember` — наблюдения ложатся в beads как «observations» с due/dep. Это ровно тот паттерн, который codex делал вручную, но теперь по расписанию.
- Предостережение из находок по t.me/gaperton_tech (сообщения 1454–1456): memory-плагины, которые ищут по памяти каждый ход, добавляют ~4k токенов без дедупликации. Поэтому: записи в beads/дневник — по запросу или из cron-джоб, не плагином на каждый ход.

## 4. Решённые вопросы (утверждено Валерием 2026-12-30)

1. **SOUL.md — разрешить merge-запись**: сохранить базовый контракт Hermes (667 байт) и добавить компактную версию гомеостаз-персоны из `clawgenius-hermes/soul-persona.md`. Писать только через явное одобрение защитного prompt'а; не обходить защиту. Дифф показать до записи.
2. **Heartbeat — паттерн `--monitor-script` + агент** (см. спеки джоб ниже).
3. **Очистка — одобрены безопасные категории** (сначала показать размеры, потом удалять):
   - Docker: dangling images / build cache (`docker system prune` по категориям, размер показать);
   - пакетные кэши: `npm cache clean --force`, `pip cache purge`;
   - старые отчёты `~/macos-mouse-runs/` старше N дней (последние 5 прогонов хранить);
   - leftovers от `claude-exit` (0xSero) — верификация и зачистка остатков.
   - **Запрещено** (как и раньше): swapfiles, snapshots, активные `.refresh-*`, `~/tools/codex` без явного разрешения, пользовательские данные, публичные посты.
4. **strato-space — ветку адаптации не зеркалить**, остаётся только `iqdoctor/ClawGenius`; strato-space остаётся чистым зеркалом upstream для синка с gaperton.
5. **Реструктуризация форка**: перенести адаптацию из `hermes-macos-mouse/` в `agents/`, рядом с исходным агентом — `agents/macos-mouse/` как «брата» `agents/computer-admin/` (git mv, история сохранится). В корневом README зафиксировать: `agents/computer-admin/` — исходная OpenClaw-версия (референс: железо Mac Pro/Linux Mint, не эта машина), `agents/macos-mouse/` — рабочая Hermes-адаптация под `hermes -p macos-mouse`. Пути в MAPPING.md и README папки поправить; `skills/macos-mouse/` не трогать; provenance (источник `15ccfde`, MIT) сохранить.
6. **Доставка — дуальная, Discord основной**: алерты watchdog'а — в Discord C&C (`--deliver room:<room_id>` — Hermes Group Chat, боты читают друг друга, будятся только @упомянутые), Telegram — второй канал (личные алерты, `--failure-deliver`).
7. **beads — жёсткий пин версии 0.49.6**: апгрейды запрещены, включая миграцию на Dolt-бэкенд. Перед работой со скиллами и cron-джобами проверять `bd --version`.

## 5. Спеки cron-джоб к реализации

Джоба 1 — homeostasis-watch (главная):
```bash
# скрипт-источник: стабилизировать вывод macos-mouse-measure.sh (убрать timestamp'ы,
# оставить: disk free %, swap free %, load avg, mem pressure) → ~/.hermes/scripts/macos-mouse-monitor.sh
hermes cron create "30m" \
  --name homeostasis-watch \
  --script macos-mouse-monitor.sh \
  --skill macos-mouse \
  --deliver room:<DISCORD_ROOM_ID> \
  --failure-deliver telegram \
  --timezone Europe/Moscow \
  --continuity
# пороги — через notepad:
hermes cron notepad homeostasis-watch set thresholds "disk<10% swap_free<10% load>8"
```
Политика тишины — из `hermes-macos-mouse/HEARTBEAT.md`: quiet hours 23:00–08:00 (критично-гомеостатические — исключение), без «тройных» сообщений, формат: наблюдение → влияние → ≤3 интента, выбор за человеком.

Джоба 2 (опционально) — beads-writer, «регулярные задачи в beads»:
```bash
hermes cron create "0 21 * * *" \
  --name beads-daily \
  --workdir /Users/vp \
  --prompt "Свести наблюдения дня: если пороги нарушались — bd create (obs, due +7d); стабильные факты — bd remember; закрыть разрешившиеся issues (vp-j2v и связанные). Не хранить секреты." \
  --deliver room:<DISCORD_ROOM_ID>
```
(Дневные сводки — в Discord C&C, чтобы агенты их читали; время 21:00 — черновое, согласовать. Для личных алертов Валерию — продублировать доставку в Telegram: `--deliver telegram` либо отдельной джобой.)

Джоба 3 (опционально) — дубль digest в Telegram (личка), как второй канал.

## 6. Задачи исследования для локального агента

1. `hermes cron status` / `doctor` / `tick` на профиле `macos-mouse`; подтвердить, что планировщик жив и `--deliver origin` попадает в нужное окно tmux Orca.
2. Стабилизировать вывод monitor-скрипта (без timestamp — иначе hash-suppression не сработает и агент будет будиться каждый тик).
3. `bd --version`: должен вернуть **0.49.6** — версия закреплена (§3, §4-№7). Если отличается — выровнять на 0.49.6, апгрейд не делать. 11 связанных issues в `~/.beads` не трогать миграциями.
4. Подтвердить отсутствие recurring-механики: `bd help` на предмет schedule/repeat.
5. Draft merge-диффа SOUL.md (базовый контракт + компактная персона ≤ ~120 строк), показать Валерию, записать только после одобрения.
6. Очистка: по категориям из п.4 показать размеры и точные команды; исполнить только одобренные.
7. Обновить `hermes-macos-mouse/MAPPING.md` и `HEARTBEAT.md`: раздел про hermes cron (monitor-script, continuity, notepad, deliver) и про композицию beads+cron.
8. Вопрос закрыт: пост gaperton о PR #1 / ClawGenius в текстовом архиве t.me/gaperton_tech не найден (~203 сообщения). Считать решённым, если не появится ссылка.
9. Реструктуризация (решение №5): `git mv hermes-macos-mouse agents/macos-mouse` на **main** (адаптация уже синхронизирована туда: de6de12), обновить пути в корневом README, README папки и MAPPING.md; убедиться, что `skills/macos-mouse/` на месте и профиль стартует.
10. Проверить версию Hermes на машине (`hermes --version`): v1.1.2 вышла 2026-12-28 — если старше, `hermes update`; после обновления сверить флаги `hermes cron create --help` и перечитать примечания к v1.2.0 (полные курируемые notes обещаны там).
11. ✅ Выполнено (main @ 78884e8): вспомогательные скиллы выложены; пути установки и матрица профилей (default, edm, geo, nikita; вне — key, school, macos-mouse) — в README и §10. Осталось перепроверить побайтное совпадение после свежего pull.
12. Согласовать README с реальностью: папка ранее декларировала «публичная ветка = санитизированные файлы, продакшн-профиль приватный», а main (de6de12) теперь несёт точные копии профильных файлов, включая USER.md/MEMORY.md с личными данными — по явному разрешению Валерия. Привести формулировки public/private и branch/main в соответствие.
13. **Гигиена контактов в публичном репо (приоритет)**:
    - Рабочее дерево: ✅ выполнено — коммит **`33f0a52`** (main): телефон `+7 (921) 945-67-70` и email удалены из `hermes-macos-mouse/memories/USER.md`, контакты — **только Telegram** (плейсхолдер `@<HANDLE-TO-FILL>` — заполнить). Проверено клоном репо: телефон был только в этом файле.
    - История: телефон в коммитах `de6de12`, `f3122a8`, `78884e8` (main). Переписывание (`git filter-repo` + force-push) — **поручено Codex Desktop**, runbook в репо: `plans/codex-desktop-discord-bot-and-keys.md` (a449a98), раздел D. Выполнять только по явному «да» Валерия.
    - После переписывания: пересоздать локальные клоны; GitHub-кэш старых SHA при необходимости инвалидировать через Support.

## 7. Границы безопасности (не менялись)

- Только read-only по умолчанию; удаления — trash, не `rm`, только одобренные категории.
- Внешние действия — только по явному одобрению; никакого молчаливого поллинга внешних сервисов.
- Секреты не хранить в beads/памяти/содержимом джоб; приватное не утекает в group-чаты.
- Контакты в публичном форке — **только Telegram**, телефоны/почты вычистить (задача п.13).
- SOUL.md — защищённый файл: запись только через approval, без обхода.
- Обновления инструментов — только с явного одобрения: **beads закреплена на 0.49.6** (пин §3, §4-№7); hermes — по п.10 с сверкой флагов cron после апдейта.

## 8. Открытые вопросы к Валерию (из этого чата)

- Каденс 30m — ок? Нужен ли второй, дневной digest? (канал доставки решён: Discord C&C основной + Telegram)
- ID Discord-комнаты C&C для `--deliver room:<DISCORD_ROOM_ID>` и chat_id Telegram-бота (создаются в задании Codex Desktop, §10-A).
- Telegram @handle Валерия для USER.md (сейчас плейсхолдер `@<HANDLE-TO-FILL>`).
- (Снят) Хранилище beads: остаёмся на закреплённой **0.49.6**, миграция на Dolt не планируется без отдельного решения.

## 9. Актуальное состояние форка и скиллов (2026-12-30)

- **main `iqdoctor/ClawGenius` @ a449a98**: ea86d7ce — merge ветки адаптации; de6de12 — синхронизация 16 профильных файлов; f3122a8 — документация скилла macos-mouse; 78884e8 — публикация вспомогательных скиллов; **33f0a52** — вычистка телефона/email из USER.md (контакты — только Telegram); **a449a98** — задание Codex Desktop в `plans/`. Ветка `hermes/macos-mouse-adaptation` @ 8fdef28 остаётся в истории.
- **Скилл macos-mouse**: в репо — `hermes-macos-mouse/skills/macos-mouse/` (SKILL.md, references/local-evidence.md, scripts замера/плана очистки; 4 файла совпадают с установленной копией побайтно). На машине — `/Users/vp/.hermes/profiles/macos-mouse/skills/macos-mouse/`. **Доступен только профилю macos-mouse**; в default, edm, geo, key, nikita, school не включён — копия в репо сама по себе скилл в другие профили не ставит.
- **Вспомогательные скиллы** (выложены: main @ 78884e8 «Publish auxiliary Hermes helper skills»):
  - `openclaw-repo-to-hermes` — установлен в `/Users/vp/.hermes/skills/migration/openclaw-repo-to-hermes/` (ref: `references/file-mapping.md`);
  - `macos-performance-diagnostics` — установлен в `/Users/vp/.hermes/skills/devops/macos-performance-diagnostics/` (ref: `references/cleanup-targets.md`);
  - это **глобальные** скиллы (`~/.hermes/skills/`): доступны профилям **default, edm, geo, nikita**; не включены в key, school, macos-mouse. Отражено в README.
- Ограничения из отчёта агента: корневой SOUL.md профиля остался системным Hermes, персона аддитивная — merge-запись (решение №1) в силе. Окно 27 Orca — статусный shell: агенту писать в чат-окно macos-mouse.

## 10. Отдельное задание: Codex Desktop (Discord-бот + api-keys + история)

Полный документ задания: **`plans/codex-desktop-discord-bot-and-keys.md`** — соседняя спека в этом же каталоге `plans/` репозитория `iqdoctor/ClawGenius` (main @ a449a98). Кратко:

- **A. Discord-бот** (`hermes-cc`): создать APP в developer portal, интенты MESSAGE CONTENT (+SERVER MEMBERS), OAuth-инвайт в C&C-сервер, получить CHANNEL_ID/GUILD_ID → подставить в cron-джобы (`--deliver room:<CHANNEL_ID>`, см. §5). Токен — файл `~/.config/secrets/discord/hermes-cc-token` (chmod 600), в конфигах только путь.
- **B. Аудит ключей**: инвентарь `~/.config/zsh/api-keys.zsh` + найти, где little-gajae хранит ключи (grep по `~/.config`, `~/tools`, `~/.hermes`). В отчётах только имена и пути, не значения.
- **C. Рефакторинг api-keys.zsh**: бэкап (chmod 600, вне git), значения → файлы в `~/.config/secrets/`, в самом файле — **только пути** и лоадер `read_secret()`; smoke-тесты `zsh -ic` и потребителей ключей.
- **D. История форка**: runbook `git filter-repo --replace-text` (все варианты телефона) + force-push main и ветки адаптации. Только после явного «да» Валерия; после — пересоздать клоны, при необходимости инвалидация кэша GitHub (SHA de6de12, f3122a8, 78884e8). strato-space не трогать.
- Разделение работ: текущие файлы вычищает z.ai-коммит (задача п.13), историю чистит Codex Desktop (раздел D), Discord+ключи — Codex Desktop (A–C).

## 11. Проверка новых версий (2026-12-30)

- **gaperton/ClawGenius**: коммитов после `15ccfde` нет (проверено сегодня) — форк актуален, переанализ не требуется.
- **NousResearch/hermes-agent: v1.1.2** (стабильная, 2026-12-28; + canary 2026-12-29) — roll-up 343 PR с v1.1.1. Релевантное:
  - **group chats across machines with no setup** — прямо про Discord C&C: мультиагентные групп-чаты между машинами без настройки;
  - **review dialog for pending memory changes** и **change drawn on approval cards for guarded file writes** — merge-запись SOUL.md теперь визуально контролируемая (дифф на карточке одобрения);
  - «offer to repeat a finished task» — триал только для новых инсталлов с метриками, к нашему сценарию не относится;
  - ускорения busy gateways; известная проблема browser-версии (чат с другой машины коннектится не к тому Hermes) — фикс в следующем релизе;
  - полные курируемые notes обещаны в **v1.2.0** — тогда перечитать и дополнить этот handoff.
- **Telegram Bot API** (внешнее, касается канала доставки): ваш слух подтвердился частично —
  - **10.0 (2026-05-08)**: боты стали видеть «certain messages sent by other bots in groups» (частично, не всё);
  - **10.5 (2026-11-22)**: `setMySettings` — бот может сам менять свои настройки, включая privacy mode, без BotFather.
  - Вывод: в Telegram читаемость «бот–бот» появилась, но частичная; полная нативная читаемость каналов по-прежнему только в Discord — выбор Discord как основного подтверждён.
