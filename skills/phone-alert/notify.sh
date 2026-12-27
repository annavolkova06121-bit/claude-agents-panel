#!/usr/bin/env bash
# Сигнал на телефон через приложение ntfy.
#   notify.sh "текст"           громко (наивысший приоритет)
#   notify.sh --quiet "текст"   обычное уведомление
# Канал берётся из переменной окружения NTFY_TOPIC. Его название работает как пароль.
set -euo pipefail

priority=5
if [ "${1:-}" = "--quiet" ]; then priority=3; shift; fi
message="${1:-}"

if [ -z "$message" ]; then
  echo 'Формат: notify.sh [--quiet] "текст"' >&2
  exit 2
fi
if [ -z "${NTFY_TOPIC:-}" ]; then
  echo 'Не задана переменная NTFY_TOPIC: добавь её в настройках среды и начни новый чат.' >&2
  exit 3
fi

# Текст идёт через stdin: так кириллица не портится и "@" в начале не читается как файл.
if ! printf '%s' "$message" | curl -sS --fail-with-body -m 20 -o /dev/null \
  -H 'Title: Claude' -H "Priority: $priority" \
  --data-binary @- "https://ntfy.sh/$NTFY_TOPIC"; then
  echo 'Сигнал не отправлен.' >&2
  exit 1
fi
echo 'Отправлено.'
