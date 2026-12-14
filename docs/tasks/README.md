# Реестр задач

Статусы: `backlog` → `in-progress` → `review` → `release` → `done` (либо `cancelled`).

| Дата | Документ | Статус | Кратко |
|------|----------|--------|--------|
| 2026-10-30 | [2026-10-30-hyprland-layout-independent-keybinds.md](2026-10-30-hyprland-layout-independent-keybinds.md) | in-progress | Хоткеи переведены на X keycode — работают одинаково на раскладках us/ru (ветка gentoo) |
| 2026-11-20 | [2026-11-20-herdr-herdr-app-stow.md](2026-11-20-herdr-herdr-app-stow.md) | done | herdr + herdr-app добавлены как stow-пакеты; секреты/IP/runtime остались локальными (gentoo `87852fdc` → master `4d5ed94a`, ubuntu `9c881d35`) |
| 2026-12-14 | [2026-12-14-herdr-tab-titles-stow.md](2026-12-14-herdr-tab-titles-stow.md) | done | скрипт автоименования вкладок herdr (tN · контекст) + systemd-units в stow-пакет herdr-tab-titles |
| 2026-12-14 | [2026-12-14-branch-alignment-gentoo-ubuntu.md](2026-12-14-branch-alignment-gentoo-ubuntu.md) | done | herdr-tab-titles протащен на gentoo (cherry-pick + leftover'ы) и ubuntu (ff), ветки выровнены |
| 2026-12-14 | [2026-12-14-herdr-tab-titles-openrc-daemon.md](2026-12-14-herdr-tab-titles-openrc-daemon.md) | done | herdr-tab-titles: режим --daemon (цикл 15 с) + автостарт из ~/.zprofile — для gentoo без systemd |
