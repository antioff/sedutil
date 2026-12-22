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

## Описание программы

### Что это и для чего

`sedutil-cli` управляет аппаратным шифрованием дисков TCG Opal 2.0 (SED). Такой
диск всегда шифрует данные сам. Утилита включает блокировку паролем: без него
после отключения питания данные прочитать нельзя.

Обычные задачи: узнать, поддерживает ли диск Opal, включить блокировку, снять
её, вернуть к жизни купленный диск, заблокированный прежним владельцем (сброс
по PSID, все данные теряются).

### Установка

От root:

```bash
apt-get update && apt-get install sedutil
```

### Настройка

Для дисков SATA ядро должно пропускать команды TPM. До перезагрузки (от root):

```bash
echo 1 > /sys/module/libata/parameters/allow_tpm
```

Постоянно: параметр ядра `libata.allow_tpm=1` в `/etc/sysconfig/grub2`
(`GRUB_CMDLINE_LINUX_DEFAULT`) и `update-grub`. Для NVMe это не нужно.

Ограничения:

- режим сна S3 при включённой блокировке не поддерживается: после сна диск
  окажется закрыт;
- чтобы вводить пароль при включении компьютера, в скрытую область диска
  (MBR shadow) записывают образ PBA. В пакете его нет, готовые образы
  выкладывает проект sedutil;
- забытый пароль восстановить нельзя, остаётся только сброс по PSID с потерей
  данных. PSID напечатан на наклейке диска.

### Как пользоваться

1. `sedutil-cli --scan`: цифра `2` в строке диска означает Opal 2.0, `No`
   значит, что поддержки нет.
2. `sedutil-cli --query /dev/sdX`: состояние (Locked, LockingEnabled, MBREnabled).
3. Сделать резервную копию данных и записать PSID с наклейки.
4. Проверить на диске без нужных данных, и только потом включать на рабочем.

Имя диска для NVMe: `/dev/nvme0`, для SATA: `/dev/sdX`.

### Примеры

Включить блокировку всего диска (данные остаются; пароль попадёт в историю
командной строки, начните строку с пробела или очистите историю):

```bash
sedutil-cli --initialSetup ПАРОЛЬ /dev/sdX
sedutil-cli --enableLockingRange 0 ПАРОЛЬ /dev/sdX
sedutil-cli --query /dev/sdX
```

Открыть заблокированный диск до следующего отключения питания:

```bash
sedutil-cli --setLockingRange 0 RW ПАРОЛЬ /dev/sdX
sedutil-cli --setMBRDone on ПАРОЛЬ /dev/sdX
partprobe /dev/sdX
```

Сменить пароль (их два: SID и Admin1):

```bash
sedutil-cli --setSIDPassword СТАРЫЙ НОВЫЙ /dev/sdX
sedutil-cli --setAdmin1Pwd СТАРЫЙ НОВЫЙ /dev/sdX
```

Выключить блокировку и сохранить данные:

```bash
sedutil-cli --revertNoErase ПАРОЛЬ /dev/sdX
sedutil-cli --revertTPer ПАРОЛЬ /dev/sdX
```

Вторая команда без успешной первой стирает диск: проверьте ответ первой.

Сбросить чужой заблокированный диск, **все данные пропадут**:

```bash
sedutil-cli --yesIreallywanttoERASEALLmydatausingthePSID PSID_БЕЗ_ДЕФИСОВ /dev/sdX
```

### Быстрые команды

| Задача | Команда |
|---|---|
| какие диски умеют Opal | `sedutil-cli --scan` |
| состояние диска | `sedutil-cli --query /dev/sdX` |
| только проверить поддержку | `sedutil-cli --isValidSED /dev/sdX` |
| разрешены ли команды для SATA | `cat /sys/module/libata/parameters/allow_tpm` |
| справка | `sedutil-cli --help` |

### Что проверено

Имена команд сверены со справкой программы. Порядок включения и снятия
блокировки взят из документации проекта, на дисках эта сборка не проверялась.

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
