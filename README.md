# Лабораторная работа №4. Работа с файловой системой в Linux

| Task | Script |
|:-:|:-|
| 1 | [`1_rm_trash.bash`](src/1_rm_trash.bash) |
| 1 | [`1_list_trash.bash`](src/1_list_trash.bash) |
| 1 | [`1_untrash.bash`](src/1_untrash.bash) |

| Task | Script |
|:-:|:-|
| 2 | [`2_backup.bash`](src/2_backup.bash) |
| 2 | [`2_backup_list.bash`](src/2_backup_list.bash) |
| 2 | [`2_upback.bash`](src/2_upback.bash) |

| Task | Script |
|:-:|:-|
| 3 | [`3_fswatch.bash`](src/3_fswatch.bash) |
| 4 | [`4_diskusage.bash`](src/4_diskusage.bash) |

## Локальное тестирование

### Установка Docker

Для запуска тестов вам потребуется установить Docker. Следуйте инструкции по установке: https://docs.docker.com/engine/install/ubuntu/.

### Запуск тестов

Из корня репозитория выполните:

```shell
docker run --pull always --rm \
  -v $(pwd)/src:/workspace/src \
  -v $(pwd)/build:/workspace/build \
  ghcr.io/ct-itmo/os-lite/hw4-checker:latest \
  ./tmain --suite file-system [--test TEST [TEST ...]]
```

Параметр `--pull always` гарантирует, что будет использована актуальная версия тестирующего образа.

Параметр `--test` принимает один или несколько wildcard-шаблонов для фильтрации тестов по имени. Например:

+ Запуск всех тестов, в имени которых содержится `fswatch` или `trash`:
```shell
--test '*fswatch*' '*trash*'
```

+ Запуск тестов с номерами от 2 до 4:

```shell
--test '[2-4]_*'
```

Ваши скрипты будут автоматически проверены в контейнере с теми же условиями, что и на сервере.

## Кодстайл для Bash

### EditorConfig

В проекте используется файл [`.editorconfig`](.editorconfig), чтобы все редакторы придерживались одинакового оформления.

Этот файл **не форматирует код автоматически**, а лишь задаёт правила для редакторов — отступы, переводы строк и т.д.

Поддержка EditorConfig есть в VS Code, JetBrains IDE, Vim и других. Если форматирование не применяется — установите плагин [EditorConfig](https://marketplace.visualstudio.com/items?itemName=EditorConfig.EditorConfig) для вашего редактора.

### Форматирование Bash-скриптов через CLI
Для автоформатирования Bash-кода используйте утилиту `shfmt`:

```shell
shfmt -i 2 -ci -w <path/to/script.bash>
```

+ `-i 2` — отступ 2 пробела

+ `-ci` — добавляет отступы внутри `if`, `case`, `for` и т.п.

+ `-w` — перезаписывает файл отформатированной версией

Установка:

```shell
sudo apt install shfmt
```

## Сдача решений на C

Если вы сдаёте решения на C, необходимо:

+ В файле [`build.sh`](src/build.sh) описан процесс сборки ваших решений с помощью CMake. Вам остаётся только добавить executables в [`CMakeLists.txt`](CMakeLists.txt).
+ Каждый bash-скрипт из списка выше должен вызывать соответствующее **скомпилированное** решение.
+ Перед коммитом проверить, что форматирование кода соответствует конфигурации [`.clang-format`](.clang-format) из корня репозитория.

**Не загружайте бинарные файлы в репозиторий** — они будут собраны при тестировании автоматически.
