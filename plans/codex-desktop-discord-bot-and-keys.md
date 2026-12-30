# Задание для Codex Desktop — Discord-бот для C&C, аудит api-keys, очистка истории форка

Дата: 2026-12-30 (обновлено по вердикту quality gate: Architect BLOCK → Critic REJECT → правки внесены; повторный проход Critic после реального прогона). Исполнитель: **Codex Desktop** (веб-доступ в Discord + локальный shell на Mac).
Смежный документ: `plans/handoff-macos-mouse-cron-beads.md` (handoff-спека; глобальный порядок исполнения — её §12).

## 0. Неотменяемые правила

- **Никогда не коммитить ключи/токены/персональные контакты в git.** В файлах конфигурации — только пути к файлам ключей.
- Токен Discord-бота не выводить в чат/логи/скриншоты целиком; при любом подозрении на утечку — Reset Token в developer portal.
- `~/.config/zsh/api-keys.zsh` и `~/.config/secrets/` — локальные файлы; в отчётах только имена переменных и пути, не значения.
- **Freeze-координация**: раздел D выполняется только в окно freeze (handoff §12): до старта — подтверждение, что в main не идут контентные коммиты других исполнителей; после force-push — все клоны пересозданы ДО любых следующих коммитов.
- Раздел D — только после явного «да» Валерия.

## A. Discord-бот для C&C-центра

1. https://discord.com/developers/applications → **New Application** → имя `hermes-cc` → Create.
2. **Bot** → получить токен; Privileged Gateway Intents: **MESSAGE CONTENT INTENT** (обязательно), **SERVER MEMBERS INTENT** (по необходимости) → Save.
3. **OAuth2 → URL Generator**: scopes `bot`, `applications.commands`; Permissions: View Channels, Send Messages, Read Message History, Add Reactions, (опц. Mention Everyone). URL открыть → добавить бота в C&C-сервер.
4. Developer Mode → создать/выбрать канал (`#hermes-cron`) → **Copy Channel ID**; скопировать **Guild ID**.
5. Токен → файл `~/.config/secrets/discord/hermes-cc-token` (mkdir -p, chmod 600). В конфигах — **только путь**.
6. **Подключить токен к Hermes** (замыкание интерфейса): вписать путь токена в конфиг Discord-доставки Hermes (какой файл конфига — зафиксировать в отчёте; сверить с `hermes cron create --help` и docs gateway). Без этого шага cron-доставка в комнату работать не будет.
7. Smoke-тест токена (токен из файла, не из истории shell):
   ```bash
   chmod 600 ~/.config/secrets/discord/hermes-cc-token
   TOKEN=$(cat ~/.config/secrets/discord/hermes-cc-token)
   curl -s -H "Authorization: Bot $TOKEN" -H "Content-Type: application/json" \
        -d '{"content":"hermes-cc smoke test"}' \
        https://discord.com/api/v10/channels/<CHANNEL_ID>/messages
   ```
8. **E2E-проверка доставки Hermes**: создать тестовую одноразовую джобу `hermes cron create "1m" --name delivery-test --prompt "Тест доставки" --deliver room:<CHANNEL_ID>`; после прогона — `hermes cron runs delivery-test` + сообщение в канале → удалить джобу. Curl доказывает токен, только этот шаг доказывает доставку.
9. Зафиксировать APPLICATION_ID, GUILD_ID, CHANNEL_ID → вписать в handoff (§4-№6, §5) и решить форму `room:<CHANNEL_ID>[@profile]` (чей gateway держит комнату).

## B. Аудит ключей: `~/.config/zsh/api-keys.zsh` и little-gajae

1. Прочитать `~/.config/zsh/api-keys.zsh` полностью. Инвентарь: `переменная → назначение → потребители`. **Список потребителей — будущий чек-лист smoke-тестов шага C.4**: составить его до рефакторинга.
2. Найти, где little-gajae хранит ключи:
   ```bash
   grep -rn --include='*.zsh' --include='*.sh' --include='*.env' \
        -e 'little-gajae' ~/.config ~/tools ~/.hermes 2>/dev/null | head -50
   ls -la ~/.little-gajae ~/.config/little-gajae ~/tools/little-gajae 2>/dev/null
   ```
3. В отчёте — только имена переменных и пути, **не значения**.

## C. Рефакторинг `api-keys.zsh`: значения → файлы, интерфейс сохраняется

1. Бэкап (вне git, с политикой удаления): `cp ~/.config/zsh/api-keys.zsh ~/.config/zsh/api-keys.zsh.bak.$(date +%F) && chmod 600 ~/.config/zsh/api-keys.zsh.bak.*`; удалить бэкапы старше 30 дней после успешного прогона всех проверок.
2. Значение каждого ключа → файл `~/.config/secrets/<name>` (chmod 600). **Каждая исходная env-переменная сохраняется** — удаление exports недопустимо (сломает потребителей codex/hermes/little-gajae):
   ```zsh
   # ~/.config/zsh/api-keys.zsh — секреты в ~/.config/secrets/ (chmod 600); здесь только пути и экспорт.
   export SECRETS_DIR="$HOME/.config/secrets"

   secret_file_<var>="$SECRETS_DIR/<name>"
   export <ORIGINAL_VAR>="$( [ -r "$secret_file_<var>" ] && cat "$secret_file_<var>" )"
   # ... по одной паре на каждый ключ из инвентаря B.1
   ```
3. Ключи little-gajae: если уже в своих файлах — не переносить, сослаться путями.
4. Smoke-тесты **по чек-листу потребителей из B.1** (не абстрактно): `zsh -ic 'echo ok'`; запуск каждого потребителя (codex, hermes, little-gajae); убедиться, что `api-keys.zsh` не упоминается ни в одном репозитории.
5. Отчёт: таблица «ключ → файл» **без значений** + результаты прогонов.

## D. Переписывание истории форка (git filter-repo + force-push) — обновлено по гейту

**Факт (проверено 2026-12-30, live):** телефон и email-адреса были в `hermes-macos-mouse/memories/USER.md` с `de6de12` (33f0a52 убрал из USER.md и телефон, и email); **позже телефон попал в тексты `plans/*.md`** (a449a98, 2120de5) и замаскирован коммитом гигиены. Итого контакт в истории main как минимум в: `de6de12`, `f3122a8`, `78884e8`, `a449a98`, `2120de5` (+ squash-хвосты). Ветка `hermes/macos-mouse-adaptation` и `strato-space` — «контактов нет» **не проверено** — проверить в шаге D.0, не верить этой строке.

Выполнять только после явного «да» Валерия и в окно freeze (§0).

```bash
# D.0 Инвентарь refs и PII — ДО клонирования
git ls-remote https://github.com/iqdoctor/ClawGenius.git
# Таблица «ref → есть ли контакт в истории → действие (переписать/удалить/оставить)».
# Известные refs: main, hermes/macos-mouse-adaptation, copilot/create-empty-npx-script (реально существует).
# Извлечь точные строки контактов для правил:
git clone --quiet https://github.com/iqdoctor/ClawGenius.git /tmp/cg-audit && cd /tmp/cg-audit
git show de6de12 -- hermes-macos-mouse/memories/USER.md | grep -E 'Phone|Email'
git log --all --format='%H %an %ae %s %b' | grep -E '945|67-70|7921|@strato|@iqdoctor' || echo "в сообщениях/авторах не найдено"
# Если найдено в сообщениях/авторах — обязателен --replace-message шаг (ниже).

# 1. Инструмент
python3 -m pip install --user git-filter-repo   # или: brew install git-filter-repo

# 2. Свежий клон (не поверх существующего!)
cd ~/tools && rm -rf ClawGenius-rewrite
git clone https://github.com/iqdoctor/ClawGenius.git ClawGenius-rewrite && cd ClawGenius-rewrite

# 3. Правила замены — ФАЙЛ НЕ КОММИТИТСЯ, генерируется локально.
#    Точные строки НЕ прописаны в этой спеке намеренно (маскировка) — взять из вывода D.0
#    и заполнить переменные (в терминале, не в спеке):
PHONE_FULL='<номер с дефисами>'; PHONE_NODASH='<номер без дефисов>'; PHONE_SPACED='<номер через пробелы>'
PHONE_TAIL='<последние 7 цифр>'; EMAIL_RESUME='<email резюме>'; EMAIL_GITHUB='<email github>'
cat > /tmp/contact-replace.txt <<EOF
$PHONE_FULL==>CONTACT-REMOVED
$PHONE_NODASH==>CONTACT-REMOVED
$PHONE_SPACED==>CONTACT-REMOVED
$PHONE_TAIL==>CONTACT-REMOVED
$EMAIL_RESUME==>CONTACT-REMOVED
$EMAIL_GITHUB==>CONTACT-REMOVED
EOF
# (файл удалить после прогона; переменные из истории shell тоже почистить при необходимости)

# 4. Переписать ВСЕ refs: блобы + commit messages
git filter-repo --force --replace-text /tmp/contact-replace.txt \
     --replace-message /tmp/contact-replace.txt --replace-refs delete-no-add

# 5. Верификация — ВСЕ варианты, блобы + сообщения:
for pat in "$PHONE_TAIL" "$PHONE_NODASH" "$PHONE_FULL" "$EMAIL_RESUME" "$EMAIL_GITHUB"; do
  git log --all --oneline -S"$pat" | grep . && echo "ОСТАЛОСЬ (blob): $pat"
  git log --all --grep="$pat" --oneline | grep . && echo "ОСТАЛОСЬ (message): $pat"
done
git rev-list --all | while read c; do git grep -lE "$PHONE_TAIL|$PHONE_NODASH" $c -- 2>/dev/null; done | sort -u
# Ожидание: весь вывод пуст.

# 6. filter-repo удаляет origin — вернуть; пушить ВСЕ переписанные refs, без глушения ошибок:
git remote add origin https://github.com/iqdoctor/ClawGenius.git
git push --force origin main
git push --force origin hermes/macos-mouse-adaptation
git push --force origin copilot/create-empty-npx-script   # если решено переписывать; иначе удалить ветку и не пушить
# Каждый push проверять по выводу; падение пуша = стоп, не игнорировать.

# 7. Уборка
rm /tmp/contact-replace.txt && rm -rf /tmp/cg-audit
```

После force-push:
- пересоздать все клоны (Mac, песочница z.ai) ДО любых следующих коммитов (handoff §12);
- запрос в GitHub Support: инвалидируйте кэш **всей старой истории main и plans-коммитов**: ea86d7ce, de6de12, f3122a8, 78884e8, 33f0a52, a449a98, 736593a, 2120de5 + SHA из таблицы D.0;
- strato-space: подтвердить отсутствие контактов клоном/поиском (сейчас утверждение не маркировано как проверенное);
- форк-отношение к gaperton сохраняется; force-push форка допустим.

## E. Итог задания

Отчёт Валерию: (1) ID бота/Guild/Channel + какой конфиг Hermes получил путь токена + результат e2e `hermes cron tick`; (2) таблица «ключ → файл» без значений + прогон чек-листа потребителей; (3) таблица refs из D.0 и вердикт по каждой ветке; (4) вывод верификации «пусто» (блобы и сообщения); (5) тикет Support и перечисленные SHA.
