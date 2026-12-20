#!/bin/sh -eu
# Перенести сборку sedutil (AltLinux) на новую версию из ALT Sisyphus.
# В p11 sedutil нет, поэтому целевой тег берётся из Sisyphus (-s).
# Подробности: ../update-alt-fork.sh и README-AFALINA.md.
# Запуск: ./update-sources.sh [-c]   (-c: ещё сборка и выкладка)
G="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
exec "$G/../update-alt-fork.sh" -d "$G" -b sedutil -s "$@"
