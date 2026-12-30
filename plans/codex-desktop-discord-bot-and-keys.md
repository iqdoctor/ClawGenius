# Задание для Codex Desktop — Discord-бот для C&C, аудит api-keys, очистка истории форка

Дата: 2026-12-30. Исполнитель: **Codex Desktop** (веб-доступ в Discord + локальный shell на Mac).
Смежный документ: handoff `handoff-macos-mouse-cron-beads.md` (контекст cron-джоб, доставка Discord+Telegram, пин beads 0.49.6).

## 0. Неотменяемые правила

- **Никогда не коммитить ключи/токены в git.** В файлах конфигурации — только пути к файлам ключей.
- Токен Discord-бота не выводить в чат/логи/скриншоты целиком; при любом подозрении на утечку — Reset Token в developer portal.
- `~/.config/zsh/api-keys.zsh` и `~/.config/secrets/` — локальные файлы; их содержимое не публиковать и не вставлять в отчёты (только имена переменных и пути).
- Раздел D (переписывание истории публичного форка) — выполнять только после явного «да» Валерия.

## A. Discord-бот для C&C-центра

1. https://discord.com/developers/applications → **New Application** → имя `hermes-cc` (или как решит Валерий) → Create.
2. Вкладка **Bot** → получить токен; включить Privileged Gateway Intents: **MESSAGE CONTENT INTENT** (обязательно), **SERVER MEMBERS INTENT** (если нужны события участников) → Save Changes.
3. **OAuth2 → URL Generator**: scopes `bot`, `applications.commands`; Bot Permissions: View Channels, Send Messages, Read Message History, Add Reactions, (опционально Mention Everyone). Сгенерированный URL открыть в браузере → добавить бота в C&C-сервер.
4. Включить Developer Mode (Настройки Discord → Расширенные). В C&C-сервере создать канал (например `#hermes-cron`) или выбрать существующий → правый клик → **Copy Channel ID**. Также скопировать **Guild (Server) ID**.
5. Токен бота сохранить в файл `~/.config/secrets/discord/hermes-cc-token` (mkdir -p, chmod 600). В конфиги записывать **только путь**.
6. Зафиксировать идентификаторы и вписать их в handoff: `--deliver room:<CHANNEL_ID>` для cron-джоб (см. handoff §5), `--failure-deliver telegram`.
7. Smoke-тест (токен из файла, не из истории shell):
   ```bash
   chmod 600 ~/.config/secrets/discord/hermes-cc-token
   TOKEN=$(cat ~/.config/secrets/discord/hermes-cc-token)
   curl -s -H "Authorization: Bot $TOKEN" \
        -H "Content-Type: application/json" \
        -d '{"content":"hermes-cc smoke test"}' \
        https://discord.com/api/v10/channels/<CHANNEL_ID>/messages
   ```
   Ожидание: HTTP 200, сообщение в канале.

## B. Аудит ключей: `~/.config/zsh/api-keys.zsh` и little-gajae

1. Прочитать `~/.config/zsh/api-keys.zsh` полностью. Инвентарь: `переменная → назначение → потребители (grep по ~/.config, ~/.hermes, ~/tools)`.
2. Найти, где little-gajae хранит ключи:
   ```bash
   grep -rn --include='*.zsh' --include='*.sh' --include='*.env' \
        -e 'little-gajae' ~/.config ~/tools ~/.hermes 2>/dev/null | head -50
   ls -la ~/.little-gajae ~/.config/little-gajae ~/tools/little-gajae 2>/dev/null
   ```
   Типовые кандидаты: `.env`, `config.yaml`, `~/.config/little-gajae/`. Итог: **точные пути** к файлам ключей little-gajae.
3. В отчёте — только имена переменных и пути, **не значения**.

## C. Рефакторинг `api-keys.zsh`: пути вместо ключей

1. Бэкап (вне git!):
   ```bash
   cp ~/.config/zsh/api-keys.zsh ~/.config/zsh/api-keys.zsh.bak.$(date +%F)
   chmod 600 ~/.config/zsh/api-keys.zsh.bak.*
   ```
2. Значение каждого ключа переложить в отдельный файл `~/.config/secrets/<name>` (chmod 600). В `api-keys.zsh` оставить **только пути и лоадер**, например:
   ```zsh
   # ~/.config/zsh/api-keys.zsh — только пути; сами ключи в ~/.config/secrets/ (chmod 600).
   export SECRETS_DIR="$HOME/.config/secrets"

   secret_file_discord_hermes_cc="$SECRETS_DIR/discord/hermes-cc-token"
   # ... по одной переменной на ключ: secret_file_<service>="<path>"

   read_secret() { [ -r "$1" ] && cat "$1"; }   # использование: TOKEN=$(read_secret "$secret_file_...")
   ```
3. Для ключей little-gajae: если они уже лежат в своих файлах — не переносить, просто сослаться путями из `api-keys.zsh`.
4. Проверки: `zsh -ic 'echo ok'` без ошибок; smoke-тест потребителя каждого ключа (codex, hermes, little-gajae); убедиться, что `api-keys.zsh` не упоминается ни в одном файле репозиториев.
5. Отчёт Валерию: таблица «ключ → файл» **без значений** + что проверено.

## D. Переписывание истории форка (git filter-repo + force-push)

Факт (проверено 2026-12-30): телефон `+7 (921) 945-67-70` попал в main в `de6de12` и остаётся в `f3122a8`, `78884e8`; ветка `hermes/macos-mouse-adaptation` чистая. Текущие файлы вычищены коммитом `33f0a52` («Scrub phone/email…»); история — нет.

Выполнять только после явного подтверждения Валерия (force-push публичного форка).

```bash
# 1. Инструмент
python3 -m pip install --user git-filter-repo   # или: brew install git-filter-repo

# 2. Свежий клон (не поверх существующего!)
cd ~/tools && rm -rf ClawGenius-rewrite
git clone https://github.com/iqdoctor/ClawGenius.git ClawGenius-rewrite
cd ClawGenius-rewrite

# 3. Правила замены (все варианты написания телефона)
cat > /tmp/phone-replace.txt <<'EOF'
+7 (921) 945-67-70==>CONTACT-REMOVED
+7(921)945-67-70==>CONTACT-REMOVED
+7 921 945-67-70==>CONTACT-REMOVED
+79219456770==>CONTACT-REMOVED
79219456770==>CONTACT-REMOVED
945-67-70==>CONTACT-REMOVED
EOF

# 4. Переписать все refs
git filter-repo --force --replace-text /tmp/phone-replace.txt --replace-refs delete-no-add

# 5. Проверка: обе команды должны быть пустыми
git log --all --oneline -S"945-67-70"
git rev-list --all | while read c; do git grep -l "945-67-70" $c --; done

# 6. filter-repo удаляет origin — вернуть и запушить
git remote add origin https://github.com/iqdoctor/ClawGenius.git
git push --force origin main
git push --force origin hermes/macos-mouse-adaptation || true

# 7. Уборка
rm /tmp/phone-replace.txt
```

После force-push:
- локальные клоны форка на Mac пересоздать (старые ссылаются на переписанные SHA);
- GitHub может продолжать отдавать старые коммиты по прямым SHA/кэшу — при необходимости запросить инвалидацию кэша у GitHub Support (указать SHA de6de12, f3122a8, 78884e8);
- `strato-space/ClawGenius` не трогать: там main @ `15ccfde`, телефона нет;
- форк-отношение к `gaperton/ClawGenius` сохраняется, force-push форка допустим.

## E. Итог задания

Отчёт Валерию: (1) ID бота/Guild/Channel и куда вписаны, (2) таблица «ключ → файл» без значений, (3) вывод проверок истории «пусто», (4) статус smoke-тестов Discord и потребителей ключей.
