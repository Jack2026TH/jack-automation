#!/bin/bash
# Выкат сайта jack.smartrentals.shop из /root/jack-automation.
# Запуск:  /root/jack-automation/deploy.sh
# Переменные (по умолчанию уже правильные):
#   SITE_URL=https://jack.smartrentals.shop
#   VIEWS_ENDPOINT=https://jack.smartrentals.shop
# Что делает: сборка vite -> бэкап текущего jack-ui -> rsync dist -> проверка origin
# (код 200 И маркер «Джек — архитектор автоматизации» в ответе).
# Если хоть одна проверка не прошла, сам возвращает бэкап на место (откат).
# Откат вручную: rsync -a --delete "$DEST".bak-<TS>/ "$DEST"/  (пути печатаются в конце).
set -euo pipefail

REPO=/root/jack-automation
DEST=/opt/rent-oleg-runtime/nginx-cutover/conf.d/jack-ui
export SITE_URL="${SITE_URL:-https://jack.smartrentals.shop}"
export VIEWS_ENDPOINT="${VIEWS_ENDPOINT:-https://jack.smartrentals.shop}"
TS=$(date +%Y%m%dT%H%M%SZ)
BACKUP="$DEST.bak-$TS"
MARKER="Джек — архитектор автоматизации"

cd "$REPO"
echo "git: $(git rev-parse --short HEAD 2>/dev/null || echo 'рабочее дерево (без коммита)')"

node_modules/.bin/vite build 2>&1 | tail -2

grep -q "views-badge" dist/index.html || { echo "FAIL: бейджа счётчика нет в dist"; exit 1; }

cp -a "$DEST" "$BACKUP"
rsync -a --delete "$REPO"/dist/ "$DEST"/

sleep 0.3
resp=$(curl -sk -w "\n%{http_code}" -H "Host: jack.smartrentals.shop" https://127.0.0.1/)
code=$(printf "%s" "$resp" | tail -n1)
if [ "$code" != "200" ]; then
  echo "FAIL: origin вернул $code, откатываю бэкап"
  rsync -a --delete "$BACKUP"/ "$DEST"/
  exit 1
fi
if ! printf "%s" "$resp" | grep -q "$MARKER"; then
  echo "FAIL: маркера нет в ответе origin (пустая страница?), откатываю бэкап"
  rsync -a --delete "$BACKUP"/ "$DEST"/
  exit 1
fi
echo "OK: выкачено. Бэкап для отката: $BACKUP"

# Ротация: держим последние 10 бэкапов, остальные удаляем (свежие — первыми).
# || true обязателен: под set -euo pipefail пустой ls без бэкапов даёт код 1 и роняет выкат.
{ ls -1dt "$DEST".bak-* 2>/dev/null | tail -n +11 | xargs -r rm -rf; } || true
