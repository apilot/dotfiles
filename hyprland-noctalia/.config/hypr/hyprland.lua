-- hyprland.lua -- Lua config for Hyprland 0.57.2
--
-- Migrated 1:1 from the hyprlang config on hypr_text (hyprland/*.conf).
-- New capability: per-output factory ICC profiles (PL2493H.icc) on both
-- external Iiyama monitors. ICC is Lua-API only -- the legacy text
-- `monitor=` line silently ignores `icc`.
--
-- Letter/digit binds use X keycodes (`code:N`) -- layout-independent (us/ru).
--
-- Validation: `Hyprland --verify-config --config <this file>`
-- NOTE: --verify-config does NOT load plugins, so `layout=hy3` / `plugin.hy3`
-- produce hy3-related false-positive warnings under verify -- expected, harmless.
-- NOTE (0.57.2): `hyprctl dispatch hy3:*` is dead -- hyprctl routes dispatch
-- through the Lua config VM and the colon in `hy3:xxx` breaks Lua parsing.
-- The only runtime path to hy3 dispatchers is hl.plugin.hy3 factories (binds
-- below); no external scripts / `hyprctl dispatch hy3:*` calls.

------------------------------------------------------------------
-- variables  (variables.conf + monitors-detected.conf)
------------------------------------------------------------------
local terminal     = "kitty"
local browser      = "zen"
local editor       = "geany"
local fileExplorer = "luciole"
local mainMod      = "SUPER"

-- detected by ~/.config/hypr/scripts/monitors-detect.sh
local DP      = "DP-1"
local DP_RATE = "74.97"
local HDMI    = "HDMI-A-1"

local home       = os.getenv("HOME") or "/home/aboyarinov"
local ICC_IIYAMA      = home .. "/.local/share/icc/PL2493H.icc"        -- factory matrix profile (DP-1)
local ICC_IIYAMA_VCGT = home .. "/.local/share/icc/PL2493H-vcgt.icc"   -- + gamma VCGT (HDMI: 6500K preset is over-bright without it)

------------------------------------------------------------------
-- monitors  (monitors.conf) + ICC
------------------------------------------------------------------
hl.monitor({ output = DP,       mode = "1920x1080@" .. DP_RATE, position = "0x0",      scale = 1.0, icc = ICC_IIYAMA })
hl.monitor({ output = "eDP-1",  mode = "1920x1080@240.00101",   position = "960x1080", scale = 1.0 })
hl.monitor({ output = HDMI,    mode = "1920x1080@75",          position = "1920x0",   scale = 1.0, icc = ICC_IIYAMA })   -- factory ICC; monitor on sRGB preset (HDMI rejects User1 like DP-1)

-- workspace -> monitor
hl.workspace_rule({ workspace = "1", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "4", monitor = DP })
hl.workspace_rule({ workspace = "5", monitor = DP })
hl.workspace_rule({ workspace = "6", monitor = DP })
hl.workspace_rule({ workspace = "7", monitor = HDMI })
hl.workspace_rule({ workspace = "8", monitor = HDMI })
hl.workspace_rule({ workspace = "9", monitor = HDMI })
hl.workspace_rule({ workspace = "11", monitor = HDMI })   -- Studio One DAW workspace

------------------------------------------------------------------
-- environment  (env.conf)
------------------------------------------------------------------
hl.env("XCURSOR_THEME", "catppuccin-mocha-dark-cursors")
hl.env("HYPRCURSOR_THEME", "catppuccin-mocha-dark-cursors")
hl.env("HYPRCURSOR_SIZE", "25")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
-- AQ_DRM_DEVICES intentionally unset: must see all cards incl. EVDI (DisplayLink).
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("GDK_DPI_SCALE", "1.0")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("GTK_THEME", "Catppuccin-Mocha-Standard-Lavender-Dark")
hl.env("XDG_MENU_PREFIX", "gentoo-")
hl.env("DBUS_SESSION_BUS_ADDRESS", "unix:path=/run/user/1000/bus")

------------------------------------------------------------------
-- config sections  (general / group / decoration / animations / misc / xwayland)
------------------------------------------------------------------
hl.config({
    general = {
        gaps_in        = 2,
        gaps_out       = 10,
        border_size    = 2,
        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(8f00ffee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = true,
        layout           = "hy3",   -- requires libhy3.so (loaded in autostart)
    },
    cursor = {
        enable_hyprcursor    = true,
        hide_on_key_press    = false,
        hide_on_touch        = false,
        no_hardware_cursors  = 0,
        sync_gsettings_theme = true,
    },
    decoration = {
        rounding            = 8,
        active_opacity      = 0.9,
        inactive_opacity    = 0.8,
        fullscreen_opacity  = 1,
        dim_inactive        = true,
        dim_strength        = 0.4,
        blur   = { enabled = true, size = 5, passes = 1 },
        shadow = { enabled = true, range = 4, render_power = 3, color = "rgba(1a1a1aee)" },
    },
    input = {
        numlock_by_default = true,
        follow_mouse       = 1,
        force_no_accel     = 0,
        sensitivity        = 0,
        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            drag_lock            = true,
        },
        tablet = {
            relative_input = true,
            output         = DP,
        },
    },
    misc     = { disable_hyprland_logo = true },
    debug    = { disable_logs = false },
    xwayland = { force_zero_scaling = true },
    -- hy3 plugin options (applied once the plugin registers at runtime)
    plugin = {
        hy3 = {
            node_collapse_policy = 0,
            autotile = { enable = true },
            -- "картотека": табы как ярлыки на папках (Catppuccin Mocha, Lavender)
            tabs = {
                height = 24, padding = 2, from_top = true,
                radius = 6, border_width = 1,
                render_text = true, text_center = false,
                text_font = "Noto Sans", text_height = 11, text_padding = 8,
                colors = {
                    -- активный ярлык — «вытащенный» язычок папки
                    active = "rgba(45475ae8)", active_border = "rgba(cba6f7d0)", active_text = "rgba(cdd6f4ff)",
                    -- активный таб на нефокусируемом мониторе
                    active_alt_monitor = "rgba(313244cc)", active_alt_monitor_border = "rgba(585b70aa)", active_alt_monitor_text = "rgba(bac2deff)",
                    -- фокус внутри группы, когда группа не в фокусе
                    focused = "rgba(313244d8)", focused_border = "rgba(585b70aa)", focused_text = "rgba(cdd6f4ff)",
                    -- «утопленные» ярлыки
                    inactive = "rgba(181825cc)", inactive_border = "rgba(11111baa)", inactive_text = "rgba(a6adc8ff)",
                    -- срочная папка
                    urgent = "rgba(f38ba8e6)", urgent_border = "rgba(f38ba8ff)", urgent_text = "rgba(11111bff)",
                    -- зафиксированный таб
                    locked = "rgba(b4befa40)", locked_border = "rgba(b4befaaa)", locked_text = "rgba(cdd6f4ff)",
                },
                blur = true, opacity = 1.0,
            },
        },
    },
})

------------------------------------------------------------------
-- animations  (animations.conf)
------------------------------------------------------------------
hl.config({ animations = { enabled = true } })
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows",    enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,  bezier = "default" })

------------------------------------------------------------------
-- per-device input  (input.conf)
------------------------------------------------------------------
for _, name in ipairs({
    "at-translated-set-2-keyboard",
    "ergohaven-k:03-pro-v1-65mm-keyboard",
    "ergohaven-k:03-pro-v1-65mm",
    "ergohaven-k:03-pro-v1-65mm-consumer-control",
    "charybdis-keyboard",
    "zmk-project-charybdis-keyboard",
    "ergohaven-k:03-pro-v1-65mm-system-control",
}) do
    hl.device({ name = name, kb_layout = "us,ru", kb_options = "grp:win_space_toggle" })
end

hl.device({ name = "ergohaven-k:03-pro-v1-65mm-mouse", sensitivity = 0.7 })
hl.device({ name = "weylus-stylus---bigme",             sensitivity = -1 })
hl.device({ name = "pen-emu",                           sensitivity = -1 })

------------------------------------------------------------------
-- window rules  (rules.conf)
------------------------------------------------------------------
-- floats by title
for _, t in ipairs({
    "^(garuda-assistant)$", "^(CopyQ)$", "^(garuda-boot-options)$",
    "^(garuda-boot-repair)$", "^(garuda-gamer)$", "^(garuda-network-assistant)$",
    "^(garuda-settings-manager)$", "^(garuda-welcome)$", "^(KMix)$", "^(Rofi)$",
    "^(org.gnome.Calculator)$", "^(org.gnome.Nautilus)$", "^(eww)$", "^(pavucontrol)$",
    "^(nm-connection-editor)$", "^(blueberry.py)$", "^(org.gnome.Settings)$",
    "^(org.gnome.Calendar)$", "^(org.gnome.design.Palette)$", "^(Color Picker)$",
    "^(Network)$", "^(transmission-gtk)$", "^(Save File)$", "^(wants to save)$",
    "^Открыть папку как$", "^(zen-browser.app wants to save)$",
}) do
    hl.window_rule({ float = true, match = { title = t } })
end

-- floats by class
for _, c in ipairs({
    "^(xdg-desktop-portal)$", "^(xdg-desktop-portal-gtk)$", "^(xdg-desktop-portal-gnome)$",
    "^(org.keepassxc.KeePassXC)$", "^(dotfiles.floating)$", "^(simple-scan)$", "^(swayimg)$",
    "^(alsamixer)$", "^(lxappearence)$", "^(nm-connection-editor)$", "^(thunderbird-esr)$",
    "^(xarchiver)$", "^(blueman-services)$", "^(PinegrowLibrary)$", "^(pavucontrol)$",
    "^(blueman-manager)$", "^(org.kde.kmix)$", "^(qt5ct)$", "^(qt6ct)$",
    "^(com.github.hluk.copyq)$",
}) do
    hl.window_rule({ float = true, match = { class = c } })
end
hl.window_rule({ float = true, match = { class = "quickshell" } })

-- EXPERIMENT (Studio One popup bug): float + фиксированный размер при map,
-- чтобы первый configure = финальный размер (меню ломаются при ресайзе),
-- и чтобы контент влезал (натуральные 1000x723 приложению мало).
hl.window_rule({ float = true, size = "1870 994", center = true, match = { class = "^com.presonus.studioapp7$" } })  -- Studio One 7
hl.window_rule({ workspace = "11 silent", fullscreen = true, match = { class = "^com.fender.studioapp8$" } })    -- Studio One 8: тихо на ws 11, фуллскрин (бар скрыт)

-- special float rules
hl.window_rule({ no_anim = true, match = { title = "^(REAPER)$" } })
hl.window_rule({ float = true, match = { modal = true } })                         -- modal windows
hl.window_rule({ float = true, match = { class = "^thunar$", title = [[^Rename\s]] } })
hl.window_rule({ float = true, match = { title = "(Select|Open)( a)? (File|Folder)(s)?" } })
hl.window_rule({ float = true, match = { title = "File (Operation|Upload)( Progress)?" } })
hl.window_rule({ float = true, match = { title = ".* Properties" } })
hl.window_rule({ float = true, match = { title = "Export Image as PNG" } })
hl.window_rule({ float = true, match = { title = "GIMP Crash Debug" } })
hl.window_rule({ float = true, match = { title = "Save As" } })
hl.window_rule({ float = true, match = { title = "Library" } })

-- xwayland popups
hl.window_rule({ no_dim = true,   no_shadow = true, rounding = 10, match = { xwayland = true, title = "win[0-9]+" } })

-- gnome calendar extras
hl.window_rule({ rounding = 0, no_shadow = true, no_anim = true, match = { class = "^org.gnome.Calendar$" } })

-- Picture-in-Picture
hl.window_rule({ move = "100%-w-2% 100%-w-3%", keep_aspect_ratio = true, float = true, pin = true,
                 match = { title = [[Picture(-| )in(-| )[Pp]icture]] } })

-- keepassxc access request
hl.window_rule({ float = true,  center = true, match = { class = "^org.keepassxc.KeePassXC$", title = [[^(KeePassXC -  Access Request)$]] } })
-- dotfiles.floating size
hl.window_rule({ size = "90% 90%", match = { class = "^dotfiles.floating$" } })
-- swayimg size
hl.window_rule({ size = "90% 90%", match = { class = "^swayimg$" } })
-- thunderbird-esr center
hl.window_rule({ center = true, match = { class = "^thunderbird-esr$" } })
-- xarchiver size
hl.window_rule({ size = "70% 60%", match = { class = "^xarchiver$" } })
-- tile rules
hl.window_rule({ tile = true, match = { initial_title = "^(Mozilla Thunderbird)$" } })
hl.window_rule({ tile = true, match = { class = "^Pinegrow$" } })
hl.window_rule({ float = true, center = true, match = { class = "^PinegrowLibrary$" } })
-- zen empty-title popup
hl.window_rule({ float = true, match = { title = "^$", class = "zen" } })
hl.window_rule({ move = "100%-w-20 70", match = { title = "^$", class = "zen" } })
-- REAPER no_focus
hl.window_rule({ no_focus = true, match = { class = "REAPER", title = "^$" } })
-- empty class/title no_blur
hl.window_rule({ no_blur = true, match = { class = "^()$", title = "^()$" } })
-- Ardour
hl.window_rule({ opacity = 1, no_dim = true, no_blur = true, opaque = true, match = { class = "^(Ardour)" } })

-- opacity rules (0.85 override 0.85 override)
for _, m in ipairs({
    { class = "^dev.noctalia.luciole$" }, { class = "^brave-browser$" },
    { title = "^(gedit)$" }, { title = "^(catfish)" }, { float = true },
}) do
    hl.window_rule({ opacity = "0.85 override 0.85 override", match = m })
end
hl.window_rule({ stay_focused = true, match = { title = "^(wofi)$" } })

------------------------------------------------------------------
-- layer rules  (rules.conf)
------------------------------------------------------------------
hl.layer_rule({ animation = "popin 80%", match = { namespace = "launcher" } })
hl.layer_rule({ blur = true, match = { namespace = "launcher" } })
for _, ns in ipairs({ "wofi", "thunar", "gedit", "gtk-layer-shell", "catfish", "brave", "ghostty", "eww_powermenu", "waybar" }) do
    hl.layer_rule({ blur = true, match = { namespace = ns } })
end
hl.layer_rule({ ignore_alpha = 0.5, match = { namespace = "noctalia-background-.*$" } })
hl.layer_rule({ blur = true,       match = { namespace = "noctalia-background-.*$" } })
hl.layer_rule({ blur_popups = true, match = { namespace = "noctalia-background-.*$" } })
-- Noctalia launcher (app search) and other panels: blur behind translucent surface
hl.layer_rule({ ignore_alpha = 0.5, match = { namespace = "noctalia-panel" } })
hl.layer_rule({ blur = true,       match = { namespace = "noctalia-panel" } })

-- panorama overlay: карточки - полупрозрачная вуаль над размытым фоном
-- (референс omarchy-panorama). Без blur вуаль выглядит как чистое стекло.
hl.layer_rule({ blur = true, ignore_alpha = 0.2, match = { namespace = "panorama" } })

------------------------------------------------------------------
-- keybinds  (keybinds.conf)
------------------------------------------------------------------
-- Letters/digits bind as X keycodes (`code:N`) -- layout-independent (us/ru);
-- layout-independent keysyms (Return, space, arrows, XF86, mouse) stay as-is.
-- hy3 plugin dispatchers (Lua factories under hl.plugin.hy3). hy3 is loaded in
-- the autostart handler (Lua has no synchronous `plugin = path`), so on the very
-- first config eval it may be absent -- the hy3 binds are guarded and register
-- once the start handler has loaded the plugin and triggered a reload.
local hy3 = hl.plugin.hy3

-- noctalia v5 shortcuts (native IPC; was v4 `qs -c noctalia-shell ipc call ...`)
hl.bind(mainMod .. " + code:40",  hl.dsp.exec_cmd("/usr/bin/noctalia msg panel-toggle launcher"))
hl.bind(mainMod .. " + CTRL + code:40", hl.dsp.exec_cmd("/usr/bin/noctalia msg settings-toggle"))
hl.bind(mainMod .. " + SHIFT + code:26", hl.dsp.exec_cmd("/usr/bin/noctalia msg panel-toggle session"))
hl.bind(mainMod .. " + code:57",  hl.dsp.exec_cmd("/usr/bin/noctalia msg panel-toggle control-center"))
hl.bind(mainMod .. " + ALT + code:46", hl.dsp.exec_cmd("/usr/bin/noctalia msg session lock"))
hl.bind(mainMod .. " + SHIFT + code:54", hl.dsp.exec_cmd("/usr/bin/noctalia msg notification-clear-history"))
hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | swappy -f -'))

-- clipboard / window switcher
hl.bind(mainMod .. " + code:55", hl.dsp.exec_cmd("/usr/bin/noctalia msg panel-toggle clipboard"))
hl.bind("ALT + Tab",       hl.dsp.exec_cmd("/usr/bin/noctalia msg panel-toggle launcher windows"))

-- panorama overlay (SUPER+Tab): открытие только - при открытом оверлее
-- клавиатура в exclusive-захвате, закрытие Esc / клик мимо. Команда в
-- скрипте: dispatch-аргументы Lua-провайдер сплайсит, пайпы/кавычки
-- прямо в бинде ломаются (кворк movecursor).
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd("/home/aboyarinov/.config/hypr/scripts/panorama-toggle.sh"))

-- panorama STAND toggle (SUPER+CTRL+Tab): временный бинд на время приёмки MG —
-- тогглит оверлей СТЕНДА (nested Hyprland на ws2), хостовый не трогает.
hl.bind(mainMod .. " + CTRL + Tab", hl.dsp.exec_cmd("/mnt/docs/develop/panorama-noctalia/panorama-noctalia-plugin/daemon/tools/stand/stand-toggle.sh"))

-- app launches / window ops
hl.bind(mainMod .. " + Return",        hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + code:28",       hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + code:24",       hl.dsp.window.close())
hl.bind(mainMod .. " + code:41",       hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + code:26",       hl.dsp.exec_cmd(fileExplorer))
hl.bind(mainMod .. " + SHIFT + code:27", hl.dsp.exec_cmd("~/.config/hypr/scripts/monitors-detect.sh"))

-- function-key apps
hl.bind(mainMod .. " + F1",  hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + F2",  hl.dsp.exec_cmd("thunderbird"))
hl.bind(mainMod .. " + CTRL + code:14", hl.dsp.exec_cmd("flatpak run com.fender.studioapp8")) -- Studio One Pro 8 (DAW)
hl.bind(mainMod .. " + F4",  hl.dsp.exec_cmd(editor))
hl.bind(mainMod .. " + F6",  hl.dsp.exec_cmd("gparted"))
hl.bind(mainMod .. " + F9",  hl.dsp.exec_cmd("meld"))
hl.bind(mainMod .. " + F12", hl.dsp.exec_cmd("galculator"))

-- blue light filter
hl.bind(mainMod .. " + code:56",  hl.dsp.exec_cmd("hyprshade on sephia"))
hl.bind(mainMod .. " + CTRL + code:56", hl.dsp.exec_cmd("hyprshade off"))

-- brightness
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%-"))
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -c backlight set +5%"))

-- scripts
hl.bind(mainMod .. " + SHIFT + code:58", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle_ext_monitors.sh"))
hl.bind(mainMod .. " + SHIFT + code:39", hl.dsp.exec_cmd("~/.config/hypr/scripts/start-workspace-apps.sh"))
hl.bind(mainMod .. " + SHIFT + code:46", hl.dsp.exec_cmd("~/.config/hypr/scripts/lock-with-monitors.sh"))

-- hy3 binds (guarded -- register once the plugin is loaded on the post-start reload)
if hy3 then
    -- NOTE: hy3:focustab "mouse" (click-to-focus hovered tab) has no direct Lua
    -- equivalent -- hl.plugin.hy3.focus_tab requires direction|index. Dropped for now.
    hl.bind(mainMod .. " + code:39", hy3.make_group("opposite", { ephemeral = "force" }))
    hl.bind(mainMod .. " + code:25", hy3.change_group("opposite"))
    hl.bind(mainMod .. " + code:53", hy3.change_group("toggletab"))

    -- move focus (arrows / ctrl+arrows / ctrl+hjkl)
    for _, kp in ipairs({
        { "left", "l" }, { "right", "r" }, { "up", "u" }, { "down", "d" },
    }) do
        hl.bind(mainMod .. " + " .. kp[1],        hy3.move_focus(kp[2]))
        hl.bind(mainMod .. " + CTRL + " .. kp[1], hy3.move_focus(kp[2]))
    end
    for _, kp in ipairs({ { "code:43", "l" }, { "code:46", "r" }, { "code:45", "u" }, { "code:44", "d" } }) do
        hl.bind(mainMod .. " + CTRL + " .. kp[1], hy3.move_focus(kp[2]))
    end

    -- move windows
    hl.bind(mainMod .. " + SHIFT + up",    hy3.move_window("u"))
    hl.bind(mainMod .. " + SHIFT + down",  hy3.move_window("d"))
    hl.bind(mainMod .. " + SHIFT + left",  hy3.move_window("l"))
    hl.bind(mainMod .. " + SHIFT + right", hy3.move_window("r"))
end

-- workspaces
for i = 1, 9 do hl.bind(mainMod .. " + code:" .. (i + 9), hl.dsp.focus({ workspace = tostring(i) })) end
hl.bind(mainMod .. " + code:19", hl.dsp.focus({ workspace = "10" }))

-- move to workspace (follow = focus the target workspace)
for i = 1, 9 do hl.bind("ALT + SHIFT + code:" .. (i + 9), hl.dsp.window.move({ workspace = tostring(i), follow = true })) end
hl.bind("ALT + SHIFT + code:19", hl.dsp.window.move({ workspace = "10", follow = true }))

-- move active window silently (no focus change)
for i = 1, 9 do hl.bind(mainMod .. " + SHIFT + code:" .. (i + 9), hl.dsp.window.move({ workspace = tostring(i), follow = false })) end
hl.bind(mainMod .. " + SHIFT + code:19", hl.dsp.window.move({ workspace = "10", follow = false }))

-- scroll workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- mouse move / resize (interactive drag)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- navigation mode
hl.bind(mainMod .. " + CTRL + SHIFT + code:19", hl.dsp.exec_cmd("~/.config/hypr/scripts/set_nav_mode.sh toggle"))
hl.bind(mainMod .. " + CTRL + SHIFT + code:18", hl.dsp.exec_cmd("~/.config/hypr/scripts/set_nav_mode.sh standard"))
hl.bind(mainMod .. " + CTRL + code:19",   hl.dsp.exec_cmd("~/.config/hypr/scripts/set_nav_mode.sh status"))

-- screenshots (fallback)
hl.bind("CTRL + Print",  hl.dsp.exec_cmd(".config/hypr/scripts/screenshot_window.sh"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(".config/hypr/scripts/screenshot_display.sh"))

-- volume
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%"))
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ 0%"))

-- media
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

-- resize submap
hl.bind(mainMod .. " + code:27", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("right", hl.dsp.window.resize({ x =  50, y =   0, relative = true }), { ["repeat"] = true })
    hl.bind("code:46", hl.dsp.window.resize({ x =  50, y =   0, relative = true }), { ["repeat"] = true })
    hl.bind("left",  hl.dsp.window.resize({ x = -50, y =   0, relative = true }), { ["repeat"] = true })
    hl.bind("code:43", hl.dsp.window.resize({ x = -50, y =   0, relative = true }), { ["repeat"] = true })
    hl.bind("up",    hl.dsp.window.resize({ x =   0, y = -50, relative = true }), { ["repeat"] = true })
    hl.bind("code:45", hl.dsp.window.resize({ x =   0, y = -50, relative = true }), { ["repeat"] = true })
    hl.bind("down",  hl.dsp.window.resize({ x =   0, y =  50, relative = true }), { ["repeat"] = true })
    hl.bind("code:44", hl.dsp.window.resize({ x =   0, y =  50, relative = true }), { ["repeat"] = true })
    hl.bind("escape", hl.dsp.submap("reset"))
end)

------------------------------------------------------------------
-- autostart  (execs.conf) -- runs once at session start
------------------------------------------------------------------
hl.on("hyprland.start", function()
    -- Lua has no synchronous `plugin = path` directive (text config only).
    -- hy3 is built manually against the system Hyprland headers and installed
    -- to /usr/lib64/libhy3.so (rebuild recipe: Obsidian "hy3 пересборка под
    -- Hyprland"; 0.57+: add -DCMAKE_CXX_FLAGS="-I/usr/include/lua5.4" --
    -- headers pull lua.h, hyprland.pc does not expose it). Load is idempotent;
    -- the reload re-evals the config so the guarded hy3 binds register
    -- (hl.plugin.hy3 exists only once loaded).
    -- NOTE: single sh -c so reload strictly follows the load (IPC race safety).
    hl.exec_cmd("sh -c 'hyprctl plugin list | grep -q hy3 || hyprctl plugin load /usr/lib64/libhy3.so; sleep 0.3; hyprctl reload'")
    -- exec (every-reload) items -- idempotent, safe to run once
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
    hl.exec_cmd("hyprctl setcursor catppuccin-mocha-dark-cursors 25")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme catppuccin-mocha-dark-cursors")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 25")
    -- exec-once items
    hl.exec_cmd("dbus-daemon --session --address=unix:path=/run/user/1000/bus --fork")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("nm-applet --indicator &")
    hl.exec_cmd("blueman-tray")
    hl.exec_cmd("~/.config/hypr/scripts/monitors-detect.sh")
    -- HDMI Iiyama PL2493H colour tuning is set via the monitor OSD (color temp
    -- 6500K + gamma 2 -- the fix for the over-bright; DP-1 uses User1 + gamma 2).
    -- These live in the monitor's NVRAM and have NO DDC VCP (gamma isn't exposed,
    -- and 'setvcp 14' would reset gamma to the preset's factory default of 1).
    -- So nothing to enforce here -- the OSD state persists across reboots.
    hl.exec_cmd("~/.local/bin/wpaperd -d")
    hl.exec_cmd("/usr/libexec/hyprpolkitagent")
    hl.exec_cmd("/usr/bin/noctalia")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("gentoo-pipewire-launcher &")
    hl.exec_cmd("exec xrdb -load ~/.Xresources")
    hl.exec_cmd("~/.config/hypr/scripts/set_nav_mode.sh standard")
end)

-- For Noctalia Color templates
require("noctalia").apply_theme()
