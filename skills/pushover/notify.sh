#!/usr/bin/env bash
# Сигнал на телефон через Pushover.
#   notify.sh "текст"           громко, повторяется каждые 30 с до подтверждения (не дольше 10 минут)
#   notify.sh --quiet "текст"   обычное уведомление, один раз
# Ключи берутся из переменных окружения PUSHOVER_TOKEN и PUSHOVER_USER.
# Звук громкого сигнала: PUSHOVER_SOUND (по умолчанию siren).
set -euo pipefail

quiet=0
if [ "${1:-}" = "--quiet" ]; then quiet=1; shift; fi
message="${1:-}"

if [ -z "$message" ]; then
  echo 'Формат: notify.sh [--quiet] "текст"' >&2
  exit 2
fi
if [ -z "${PUSHOVER_TOKEN:-}" ] || [ -z "${PUSHOVER_USER:-}" ]; then
  echo 'Не заданы PUSHOVER_TOKEN и PUSHOVER_USER: добавь их в настройках среды и начни новый чат.' >&2
  exit 3
fi

args=(--form-string "message=$message" --form-string "title=Claude")
if [ "$quiet" = 0 ]; then
  args+=(--form-string "priority=2" --form-string "retry=30" --form-string "expire=600"
         --form-string "sound=${PUSHOVER_SOUND:-siren}")
fi

# Ключи идут через stdin, чтобы их не было видно в списке процессов.
response=$(printf 'form-string = "token=%s"\nform-string = "user=%s"\n' "$PUSHOVER_TOKEN" "$PUSHOVER_USER" |
  curl -sS -m 20 -K - "${args[@]}" https://api.pushover.net/1/messages.json)

if printf '%s' "$response" | grep -Eq '"status": *1[,}]'; then
  echo 'Отправлено.'
else
  echo "Pushover не принял сообщение: $response" >&2
  exit 1
fi
