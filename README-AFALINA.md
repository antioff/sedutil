# sedutil: сборка ALT Sisyphus для p11 (AltLinux)

Пакет `sedutil`: утилита `sedutil-cli` для дисков с аппаратным
шифрованием TCG Opal 2.0 (SED): включить и снять блокировку, сменить
пароль, сбросить диск по PSID (с наклейки). Для SATA нужен параметр ядра
`libata.allow_tpm=1`, для NVMe не нужен. Пример: `sedutil-cli --scan`.

В p11 пакета нет, в Sisyphus есть `1.20.0-alt1`. Этот репозиторий: клон
gear ALT (`git.altlinux.org/gears/s/sedutil.git`, remote `origin`), ветка
`afalina` от тега ALT. Наших изменений кода нет, только пересборка для
p11: `Release: <релиз ALT>.afalina1`, этот файл и `update-sources.sh`.
Upstream: github.com/Drive-Trust-Alliance/sedutil, лицензия GPL-3.0.
Зеркало на GitHub: `antioff/sedutil` (публичный).

## Сборка и выкладка

```bash
~/aflinux/git/RPM/build-gear.sh sedutil
```

## Обновление

```bash
cd ~/aflinux/git/RPM/sedutil
./update-sources.sh        # слить новый тег ALT из Sisyphus в afalina
./update-sources.sh -c     # то же и сборка с выкладкой
```

Общий скрипт `../update-alt-fork.sh -s`: fetch тегов ALT, merge новейшего
тега Sisyphus в `afalina`, spec трёхсторонним слиянием, `Release
<ALT>.afalina1`, changelog, коммит, тег. Когда sedutil появится в p11,
убрать `-s` в `update-sources.sh` (тогда цель: версия p11), а если версия
в p11 не ниже нашей, пакет можно не собирать вовсе.

Вручную: `git fetch --tags origin`, `git merge НОВЫЙ_ТЕГ`, в spec
`Release: <ALT>.afalina1`, `add_changelog`, `git commit`,
`gear-create-tag`, `build-gear.sh sedutil`.

## Что встроено и почему

Ничего: из системы только glibc и libstdc++.
