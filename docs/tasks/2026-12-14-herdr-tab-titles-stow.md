# herdr-tab-titles: stow-пакет

- **Дата**: 2026-12-14
- **Статус**: done

## Задача

Скрипт автоименования вкладок herdr (`~/.local/bin/herdr-tab-titles` + systemd-user
units) должен жить в репозитории dotfiles через stow, чтобы разворачиваться на других
машинах.

## Контекст

Скрипт пишет в GUI-видимое поле имени вкладки herdr-app (app-сокет `tab.rename`,
fallback — layout-doc «herdr-app» в core): формат «tN · контекст». `hc label where=`
GUI не показывает. Подробности механики — заметка
«herdr-auto-title — установка и настройка» в Obsidian vault.

## Решение

Отдельный stow-пакет `herdr-tab-titles/` (не внутри пакета `herdr`: там `config.toml`
на части машин ещё реальный файл — не создавать конфликтов adopt'а):

```
herdr-tab-titles/
├── .local/bin/herdr-tab-titles          # python3, 755
└── .config/systemd/user/
    ├── herdr-tab-titles.service         # oneshot, ExecStart=%h/.local/bin/herdr-tab-titles
    └── herdr-tab-titles.timer           # OnBootSec=15, OnUnitActiveSec=15
```

Установка:

```bash
cd ~/dotfiles && stow -t "$HOME" --no-folding herdr-tab-titles
systemctl --user daemon-reload && systemctl --user enable --now herdr-tab-titles.timer
```

## Машинно-локальное (в репо не попадает)

- `~/.cache/herdr-tab-titles.json` — runtime-стейт auto/manual (pin ручных имён);
- сокеты, логи, session-файлы herdr — как раньше.

## Проверка

- timer enabled + active; ручной тик `systemctl --user start herdr-tab-titles.service`
  → journal `ok: channel=app auto=7 manual=[]` (через симлинки в пакет);
- `--no-folding` — пофайловые симлинки, чужие файлы каталогов не затронуты.
