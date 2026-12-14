# Выравнивание веток gentoo/ubuntu по herdr-tab-titles

- **Дата:** 2026-12-14
- **Статус:** done
- **Ветки:** gentoo, ubuntu (master — источник)

## Задача

Протащить доработку herdr-вкладок (stow-пакет `herdr-tab-titles`, master `b28a60dc`) на ветки `gentoo` и `ubuntu`:

- `gentoo` — коммит отсутствовал, ветка была на `f2ddcac1` + несинхронизированные live-sync leftover'ы;
- `ubuntu` — локальная `9c881d35` на 1 коммит позади `origin/ubuntu` `bb224d11` (чистый fast-forward).

## Что сделано

1. **gentoo, leftover'ы** — `cb7c8f97` «chore: sync config leftovers — herdr layout, hypr/noctalia, nvim lock, zed» (5 файлов: herdr layout, hyprland.lua, noctalia settings, nvim lazy-lock, zed settings).
2. **gentoo, cherry-pick `b28a60dc`** → `1e9e5128`. Конфликты:
   - `docs/tasks/README.md` — оставлена строка gentoo от 2026-11-20 (с SHA-деталями), добавлена строка 2026-12-14 из master;
   - `nvim/.config/nvim/lazy-lock.json` — взята версия master (новее/полнее), `git diff master` пуст.
3. **ubuntu** — fast-forward `9c881d35` → `bb224d11` через `git fetch origin ubuntu:ubuntu` (без checkout).
4. **gentoo запушен** в origin.

## Результат

- `herdr-tab-titles` (скрипт + systemd service/timer + док-документ) присутствует на всех трёх ветках: master `b28a60dc`, gentoo `1e9e5128`, ubuntu `bb224d11`.
- Рабочее дерево gentoo чистое по отслеживаемым файлам.

## Не вошло (untracked, оставлены как есть)

- `opencode/.config/opencode/docs/`, `opencode/.config/opencode/plugin/docs/` — сгенерированные доки opencode-плагинов;
- `zed/.config/zed/settings.json.bak` — резервная копия.
