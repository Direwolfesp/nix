{
  inputs,
  lib,
  config,
  systemSettings,
  userSettings,
  pkgs,
  ...
}:
let
  cfg = config.modules.hyprland;
  browser = lib.getExe pkgs.${userSettings.web_browser};
  terminal = lib.getExe pkgs.${userSettings.term};
in
{
  options = {
    modules.hyprland.enable = lib.mkEnableOption "hyprland";
  };

  config = lib.mkIf cfg.enable {
    # Extra packages for hyprland
    home.packages = with pkgs; [
      jellyfin-mpv-shim
      vicinae
      brightnessctl
      waypaper
      grimblast
      hyprpicker
      hyprpaper
      hyprlock
      hyprshot
      lua-language-server
      slurp
      wlogout
      wl-clipboard
      tesseract
    ];

    # Extern scripts to be made accesible to hyprland.lua
    xdg.configFile = {
      "hypr/lua/dvd_anim.lua".source = ./lua/dvd_anim.lua;
    };

    # Some important services
    services.cliphist.enable = true;
    services.cliphist.allowImages = true;

    wayland.windowManager.hyprland = {
      enable = true;

      configType = "lua";

      systemd.variables = [ "--all" ];

      plugins = [
        # screenshots plugin
        inputs.hyprcapture.packages.${pkgs.stdenv.hostPlatform.system}.hyprcapture
      ];

      extraConfig = /* lua */ ''
        -------------- Variables --------------
        local mainMod = "SUPER"
        local browser = "${browser}"
        local filemanager = "dolphin"
        local terminal = "zellij terminal --create master"
        local terminal_alt = "${terminal}"
        local HOME = os.getenv("HOME")
        local XDG_CONFIG = os.getenv("XDG_CONFIG_HOME") or (HOME .. "/.config")
        local LAUNCHERS = {
          dms = {
            launcher = "dms ipc call spotlight toggle",
            clipboard = "dms ipc call spotlight toggle",
            settings = "dms ipc call settings toggle",
            emoji = "smile",
            calculator = "rofi -show calc -modi calc -no-show-mati -no-sort"
          },
          vicinae = {
            launcher = "vicinae toggle",
            clipboard = "vicinae vicinae://launch/clipboard/history",
            settings = "vicinae vicinae://launch/core/settings",
            emoji = "vicinae vicinae://launch/core/search-emojis",
            calculator = "vicinae vicinae://launch/calculator/history"
          }
        }

        -------------- Modules --------------
        local dvd = require("./lua/dvd_anim.lua")

        -------------- Envs ------------------

        -- XDG Desktop Session
        hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
        hl.env("XDG_SESSION_TYPE", "wayland")
        hl.env("XDG_SESSION_DESKTOP", "Hyprland")

        -- Qt
        hl.env("QT_QPA_PLATFORM", "wayland")
        hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
        hl.env("QT_QPA_PLATFORMTHEME_QT6", "gtk3")
        hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
        hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

        -- Electron
        hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
        -- GTK
        hl.env("GDK_SCALE", "1")
        -- Mozilla
        hl.env("MOZ_ENABLE_WAYLAND", "1")
        -- Cursor
        hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
        hl.env("XCURSOR_SIZE", "24")
        -- AppImage
        hl.env("APPIMAGELAUNCHER_DISABLE", "1")

        -------------- Autostart --------------
        hl.on("hyprland.start", function()
          -- Load cliphist history
          hl.exec_cmd("wl-paste --watch cliphist store")
          -- Vicinae launcher
          hl.exec_cmd("vicinae server")
          -- NOOP on Nixos
          hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
          -- Fixes cursor themes in gnome apps under hyprland
          hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme '${config.home.pointerCursor.name}'")
          hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size ${lib.toString config.home.pointerCursor.size}")
        end)

        -------------- Binds --------------
        -- Applications
        hl.bind(mainMod .. " + RETURN",    hl.dsp.exec_cmd(terminal))
        hl.bind("CTRL + RETURN",           hl.dsp.exec_cmd(terminal_alt))
        hl.bind(mainMod .. " + w",         hl.dsp.exec_cmd(browser))
        hl.bind(mainMod .. " + e",         hl.dsp.exec_cmd(filemanager))
        hl.bind(mainMod .. " + m",         hl.dsp.exec_cmd("jellyfin-mpv-shim --gui"))
        hl.bind(mainMod .. " + SHIFT + m", hl.dsp.exec_cmd("pear-desktop"))
        hl.bind(mainMod .. " + d",         hl.dsp.exec_cmd("discord-phoenix"))
        hl.bind(mainMod .. " + SHIFT + e", hl.dsp.exec_cmd(terminal_alt .. " -e yazi"))
        hl.bind(mainMod .. " + c",         hl.dsp.exec_cmd("zeditor"))
        hl.bind(mainMod .. " + CTRL + e",  hl.dsp.exec_cmd(LAUNCHERS.vicinae.emoji))
        hl.bind(mainMod .. " + o",         hl.dsp.exec_cmd(LAUNCHERS.vicinae.calculator))

        -- Windows
        hl.bind(mainMod .. " + Q",         hl.dsp.window.close() ,                               { description = "Close active window" })
        hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen" }),    { description = "Set active window to fullscreen" })
        hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }),     { description = "Fullscreen with gaps/borders" })
        hl.bind(mainMod .. " + CTRL + F",  hl.dsp.exec_cmd("fullscreenstate 2 0"),               { description = "Internal fullscreen state" })
        hl.bind(mainMod .. " + T",         hl.dsp.window.float(),                                { description = "Toggle active windows into floating mode" })
        hl.bind(mainMod .. " + I",         hl.dsp.layout("split"),                               { description = "Toggle split" })
        hl.bind(mainMod .. " + tab",       hl.dsp.workspace.toggle_special("special"),           { description = "special workspace" })
        hl.bind(mainMod .. " + z",         hl.dsp.window.move({ workspace = "special" }),        { description = "move window to special workspace" })

        -- Group
        hl.bind(mainMod .. " + G ", hl.dsp.group.toggle(), { description = "toggle window group" })
        hl.bind("ALT + l",        hl.dsp.group.next(),   { description = "change window focus forward in a group" })
        hl.bind("ALT + h",        hl.dsp.group.prev(),   { description = "change window focus backward in a group" })

        local resize_factor = 40
        local directions = {
          ['l'] = {x = resize_factor * 1,  y = 0,                  dir = "r"},
          ['h'] = {x = resize_factor * -1, y = 0,                  dir = "l"},
          ['j'] = {x = 0,                  y = resize_factor * 1,  dir = "d"},
          ['k'] = {x = 0,                  y = resize_factor * -1, dir = "u"},
        }

        -- Focus and direction binds
        for key, info in pairs(directions) do
          hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = info.dir }), {
            description = "Move focus to " .. info.dir
          })
          hl.bind(mainMod .. " + CTRL + " .. key, hl.dsp.window.move({ direction = info.dir }), {
            description = "Move window " .. info.dir
          })
          hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.resize({ x = info.x, y = info.y, relative = true }), {
            repeating = true,
            description = "resize window with keyboard"
          })
        end

        -- Workspaces
        for w = 1, 10 do
          local num = w % 10
          hl.bind(mainMod .. " + " .. num, hl.dsp.focus({ workspace = w }), {
            description = "move focus to workspace " .. w
          })
          hl.bind(mainMod .. " + SHIFT + " .. num, hl.dsp.window.move({ workspace = w, follow = true }), {
            description = "move window to workspace " .. w
          })
        end

        -- swap workspaces
        hl.bind("Alt_L + Tab", hl.dsp.workspace.swap_monitors({ monitor1 = 0, monitor2 = 1 }), {
          description = "swap current workspaces of two monitors"
        })

        -- mouse
        hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Move a window with the mouse" })
        hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize a window with the mouse" })

        -- Actions
        hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"),           { description = "reload the config" })
        hl.bind("CTRL + SHIFT + u",        hl.dsp.exec_cmd("volume --mode up 20"),      { description = "+20% volume for focused window" })
        hl.bind("CTRL + SHIFT + d",        hl.dsp.exec_cmd("volume --mode down 20"),    { description = "-20% volume for focused window" })
        hl.bind("CTRL + SHIFT + m",        hl.dsp.exec_cmd("volume --mode togglemute"), { description = "mute focused window" })
        hl.bind("SUPER + SHIFT + v",       hl.dsp.exec_cmd("dl-clip --temp"),           { description = "Download clipboard url to temp location" })
        hl.bind("SUPER + CTRL + v",        hl.dsp.exec_cmd("dl-clip --perm"),           { description = "Download clipboard url to perm location" })

        -- hyprcapture screenshots
        hl.bind("SHIFT + PRINT", function() hl.plugin.hyprcapture.open_editor() end)

        hl.bind("F4",                          hl.dsp.exec_cmd("toggle-microphone.nu"),                   { description = "mutes microphone" })
        hl.bind("F9",                          hl.dsp.send_shortcut({ mods = "", key = "F9", window = "class:com.obsproject.Studio" }), { description = "start recording in obs" })
        hl.bind(mainMod .. " + p",             hl.dsp.exec_cmd("hyprfreeze -a"),                          { description = "freezes current app" })
        hl.bind(mainMod .. " + u ",            dvd.toggle_window,                                         { description = "tag floating window so it moves like dvd" })

        -- Menus
        hl.bind(mainMod .. " + SHIFT + space", hl.dsp.exec_cmd(LAUNCHERS.dms.launcher),                          { description = "secondary app launcher" })
        hl.bind(mainMod .. " + space",         hl.dsp.exec_cmd(LAUNCHERS.vicinae.launcher),                      { description = "Open application launcher" })
        hl.bind(mainMod .. " + V",             hl.dsp.exec_cmd(LAUNCHERS.vicinae.clipboard),                     { description = "Open clipboard manager" })
        hl.bind(mainMod .. " + minus",         hl.dsp.exec_cmd(LAUNCHERS.vicinae.settings),                      { description = "Open settings" })
        hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.exec_cmd(LAUNCHERS.dms.settings),                          { description = "Open settings" })
        hl.bind("XF86Calculator",              hl.dsp.exec_cmd("qalculate-gtk"),                                 { description = "Open calculator" })
        hl.bind(mainMod .. " + CTRL + W",      hl.dsp.exec_cmd("dms ipc call dankdash wallpaper"),               { description = "Open wallpaper selector" })
        hl.bind(mainMod .. " + CTRL + Q",      hl.dsp.exec_cmd("dms ipc call powermenu toggle"),                 { description = "Power menu" })
        hl.bind("XF86AudioMicMute",            hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { description = "Toggle microphone" })
        -- hl.bind("XF86Lock",               hl.dsp.exec_cmd("dms ipc call lock lock"), { description = "Lock screen" })

        -- Audio
        hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("dms ipc call audio increment 3"), {
          repeating = true,
          description = "Increase volume",
          locked = true
        })
        hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("dms ipc call audio decrement 3"), {
          repeating = true,
          description = "Decrease volume",
          locked = true
        })

        -- Player
        hl.bind("XF86AudioMute",  hl.dsp.exec_cmd("dms ipc call audio mute"), { description = "Toggle mute" })
        hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"),    { description = "Audio play/pause" })
        hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"),         { description = "Audio pause" })
        hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),          { description = "Next track" })
        hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),      { description = "Previous track" })

        -- Brightness controls
        hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("dms ipc call brightness increment 5"), {
          repeating = true,
          description = "Increase brightness"
        })
        hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("dms ipc call brightness decrement 5"), {
          repeating = true,
          description = "Decrease brightness"
        })

        -------------- Monitors --------------
        hl.monitor({
          output = "DP-2",
          mode = "highres highrr",
          position = "0x0",
          scale = "1",
          vrr = true,
        })

        hl.monitor({
          output = "DP-3",
          mode = "highres highrr",
          position = "1920x0",
          scale = "1",
          vrr = true,
        })

        ------------- Look and feel -------------
        -- General
        hl.config({
          general = {
            gaps_out = 8,
            border_size = 0,

            col = {
              active_border = "rgba(717070ff)",
              inactive_border = "rgba(d0d0d0ff)",
            },

            layout = "dwindle",
            resize_on_border = true,
          },
        })

        -- Decoration
        hl.config({
          decoration = {
            rounding = 12,

            active_opacity = 1.0,
            inactive_opacity = 0.9,
            fullscreen_opacity = 1.0,

            blur = {
              enabled = true,
              size = 6,
              passes = 2,
              new_optimizations = true,
              ignore_opacity = false,
            },

            shadow = {
              enabled = true,
              range = 30,
              render_power = 4,
              offset = { 0, 5 },
              color = "rgba(00000070)",
            },
          },
        })

        -- Groups
        hl.config({
          group = {
            col = {
              border_active = {
                colors = { "rgba(a800ff00)", "rgba(3844ff00)" },
                angle = 90,
              },

              border_inactive = {
                colors = { "rgba(000099ff)", "rgba(b3ee1a00)" },
                angle = 120,
              },

              border_locked_active = {
                colors = { "rgba(22445500)", "rgba(33445500)" },
                angle = 120,
              },
            },

            groupbar = {
              enabled = true,
              font_size = 12,
              height = 1,
              indicator_height = 4,
              text_color = "rgba(ffffff77)",

              col = {
                active = "rgba(3844ff41)",
                inactive = "rgba(00000000)",
              },
            },
          },
        })

        -- Dwindle
        hl.config({ dwindle = { preserve_split = true } })

        -- Master
        hl.config({ master = { new_status = "master" } })

        -- Scrolling
        hl.config({
          scrolling = {
            direction = "up",
            column_width = 0.9,
            fullscreen_on_one_column = true,
          }
        })
        hl.bind(mainMod .. " + comma", hl.dsp.layout("swapcol l"))
        hl.bind(mainMod .. " + period", hl.dsp.layout("swapcol r"))
        hl.bind(mainMod .. " + x", hl.dsp.layout("consume"), { desc = "Move focused window into the previous column" })
        hl.bind(mainMod .. " + SHIFT + x", hl.dsp.layout("expel"), { desc = "Expel focused window out into its own column" })

        -- Misc
        hl.config({
          misc = {
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
            vrr = 1,
            initial_workspace_tracking = 2,
            animate_manual_resizes = true,

            enable_swallow = false,
            swallow_regex = "^(com.mitchellh.ghostty)",
          },
        })

        -- Binds
        hl.config({
          binds = {
            workspace_back_and_forth = true,
            allow_workspace_cycles = true,
          },
        })

        -- Cursor
        hl.config({
          cursor = {
            hide_on_key_press = true,
            zoom_factor = 1,
            zoom_rigid = true,
          },
        })

        -- Input and keyboard
        hl.config({
          input = {
            kb_layout = "es",
            kb_options = "caps:swapescape",
            accel_profile = "flat",
            follow_mouse = 1,
            float_switch_override_focus = 0,

            touchpad = {
              ${
                if systemSettings.host == "Laptop" then
                  /* lua */ ''
                    natural_scroll = true,
                    middle_button_emulation = true,
                    clickfinger_behavior = true,       
                    drag_lock = true,
                    scroll_factor = 0.7,
                  ''
                else
                  /* lua */ ''
                    natural_scroll = false,
                  ''
              }
            },
            sensitivity = 0,
            repeat_rate = 40,
            repeat_delay = 400,
          },
        })

        ------------- Windowrules  -------------
        -- Pavucontrol
        hl.window_rule({
          name = "pavucontrol-floating",
          match = { class = ".*org.pulseaudio.pavucontrol.*" },
          float = true,
          center = true,
          size = { 700, 600 },
        })

        -- Waypaper
        hl.window_rule({
          name = "waypaper-floating",
          match = { class = ".*waypaper.*" },
          float = true,
          size = { 800, 700 },
          center = true,
        })

        -- Blueman
        hl.window_rule({
          match = { initial_class = "^(blueman-manager)$" },
          float = true,
        })

        -- Network manager editor
        hl.window_rule({
          match = { initial_class = "^(nm-connection-editor)$" },
          float = true,
        })

        -- Qalculate
        hl.window_rule({
          match = { initial_class = "^(qalculate-gtk)$" },
          float = true,
        })

        -- Smile emoji picker
        hl.window_rule({
          name = "smile-picker",
          match = { initial_class = "^(it.mijorus.smile)$" },
          float = true,
          size = { 805, 500 },
        })

        -- KDE file picker
        hl.window_rule({
          name = "kde-file-picker",
          match = { initial_class = "^(org.freedesktop.impl.portal.desktop.kde)$" },
          float = true,
          size = { 805, 500 },
        })

        -- Hyprland share picker
        hl.window_rule({
          name = "hyprland-share-picker",
          match = { initial_class = "^(hyprland-share-picker)$" },
          float = true,
          size = { 805, 500 },
        })

        -- Zen browser focus fix
        hl.window_rule({
          name = "zen-focus-on-activate",
          match = { initial_class = "zen" },
          focus_on_activate = true,
        })

        -- VLC
        hl.window_rule({
          name = "vlc-floating",
          match = { initial_title = "VLC media player", },
          float = true,
          size = { 1252, 759 },
          center = true,
        })

        -- Krusader popup focus
        hl.window_rule({
          name = "krusader-popup-focus",
          match = {
              class = "^org.kde.krusader",
              float = true,
          },
          stay_focused = true,
        })

        -- Vicinae blur
        hl.layer_rule({
          match = { namespace = "vicinae" },
          name = "vicinae-blur",
          blur = true,
          ignore_alpha = 0,
        })

        -- Vicinae disable animation
        hl.layer_rule({
          match = { namespace = "vicinae" },
          name = "vicinae-no-animation",
          no_anim = true,
        })

        -- Optional fullscreen sync disable for Zen
         -- hl.window_rule({
         --     match = { initial_class = "zen", },
         --     syncfullscreen = false,
         -- })

        -------------- Animations  --------------
        hl.config({
          animations = {
            enabled = true
          }
        })

        -- Bezier curves
        hl.curve("linear",        { type = "bezier", points = { {   0,    0}, {1,       1} } })
        hl.curve("md3_standard",  { type = "bezier", points = { { 0.2,    0}, {0,       1} } })
        hl.curve("md3_decel",     { type = "bezier", points = { {0.05,  0.7}, {0.1,     1} } })
        hl.curve("md3_accel",     { type = "bezier", points = { { 0.3,    0}, {0.8,  0.15} } })
        hl.curve("overshot",      { type = "bezier", points = { {0.05,  0.9}, {0.1,   1.1} } })
        hl.curve("crazyshot",     { type = "bezier", points = { { 0.1,  1.5}, {0.76, 0.92} } })
        hl.curve("hyprnostretch", { type = "bezier", points = { {0.05,  0.9}, {0.1,   1.0} } })
        hl.curve("menu_decel",    { type = "bezier", points = { { 0.1,    1}, {0,       1} } })
        hl.curve("menu_accel",    { type = "bezier", points = { {0.38, 0.04}, {1,    0.07} } })
        hl.curve("easeInOutCirc", { type = "bezier", points = { {0.85,    0}, {0.15,    1} } })
        hl.curve("easeOutCirc",   { type = "bezier", points = { {   0, 0.55}, {0.45,    1} } })
        hl.curve("easeOutExpo",   { type = "bezier", points = { {0.16,    1}, {0.3,     1} } })
        hl.curve("softAcDecel",   { type = "bezier", points = { {0.26, 0.26}, {0.15,    1} } })
        hl.curve("md2",           { type = "bezier", points = { { 0.4,    0}, {0.2,     1} } })

        -- Animations
        hl.animation({ leaf = "windows",          enabled = true,  speed = 3,   bezier = "md3_decel",   style = "popin 60%" })
        hl.animation({ leaf = "windowsIn",        enabled = true,  speed = 3,   bezier = "md3_decel",   style = "popin 60%" })
        hl.animation({ leaf = "windowsOut",       enabled = true,  speed = 3,   bezier = "md3_accel",   style = "popin 60%" })
        hl.animation({ leaf = "border",           enabled = true,  speed = 10,  bezier = "default" })
        hl.animation({ leaf = "fade",             enabled = true,  speed = 3,   bezier = "md3_decel" })
        hl.animation({ leaf = "layers",           enabled = false, speed = 2,   bezier = "md3_decel",   style = "slide" })
        hl.animation({ leaf = "layersIn",         enabled = true,  speed = 3,   bezier = "menu_decel",  style = "slide" })
        hl.animation({ leaf = "layersOut",        enabled = true,  speed = 1.6, bezier = "menu_accel" })
        hl.animation({ leaf = "fadeLayersIn",     enabled = true,  speed = 2,   bezier = "menu_decel" })
        hl.animation({ leaf = "fadeLayersOut",    enabled = true,  speed = 4.5, bezier = "menu_accel" })
        hl.animation({ leaf = "workspaces",       enabled = true,  speed = 2.3, bezier = "softAcDecel", style = "slide" })
        hl.animation({ leaf = "specialWorkspace", enabled = false, speed = 3,   bezier = "md3_decel",   style = "slidefadevert 15%" })
        hl.animation({ leaf = "specialWorkspace", enabled = true,  speed = 3,   bezier = "md3_decel",   style = "slidevert" })


        -------------- Plugins  --------------

        local function is_plugin_loaded(plugin)
          for _, p in pairs(hl.get_loaded_plugins()) do
              if string.lower(p.name) == plugin then return true end
          end
          return false
        end

        if is_plugin_loaded("hyprcapture") then
          hl.config({
            plugin = {
              hyprcapture = {
                -- =========================================================
                -- CAPTURE BEHAVIOUR
                -- =========================================================
                default_mode = "region",                   -- Default: "region". Initial capture mode: "region", "fullscreen", or "window".
                fullscreen_scope = "all",                  -- Default: "all". "all" captures the combined desktop; "current" captures the monitor under the cursor; "per-monitor" saves individual screenshots per display.
                overlay_scope = "fix",                     -- Default: "fix". "fix" keeps the overlay on its starting monitor; "focus" follows the pointer; "all" displays it on every monitor.
                window_background = "follow-system",      -- Default: "follow-system". Background behind transparent window pixels: "follow-system", "white", "black", "real", or "transparent".
                window_border = "keep",                    -- Default: "keep". Keep window decorations or remove the window border.
                window_shadow = "keep",                    -- Default: "keep". Keep window shadows or remove them.
                include_cursor = false,                    -- Default: false. Include the cursor position captured when the screenshot session starts.
                language = "auto",                         -- Default: "auto". UI language: "auto", "en", "zh_CN", "zh_TW", "ja", "de", "fr", "es", or "ko".

                fusion_mode = true,                        -- Default: true. Combines region and window selection: drag for a region, click a window to capture it, click the background for its monitor.
                capture_fullscreen_clients_as_monitor = false, -- Default: false. In window/fusion mode, capture the entire monitor when selecting a fullscreen client instead of just that client.
                dynamic_window_metadata = true,            -- Default: true. Resolve filename and notification window metadata from the actual capture target instead of always using the focused window.
                window_wheel_scroll = true,                -- Default: true. Enable mouse-wheel/touchpad scrolling to cycle through selectable windows.
                window_wheel_scope = "workspace",          -- Default: "workspace". "workspace" cycles windows on the current workspace/output; "under-cursor" cycles only windows beneath the pointer.
                fullscreen_preview_rounding = "auto",      -- Default: "auto". Detect fullscreen desktop corner rounding automatically; use a number to force a radius or 0 for square corners.

                confirm_before_capture = false,            -- Default: false. Require confirmation after selecting a target before capturing.
                allow_quick = false,                       -- Default: false. Allow quick() to capture immediately without confirmation; enable only if your IPC policy is appropriately restricted.
                remember_settings = false,                -- Default: false. Remember supported dropdown choices between sessions in last-settings.ini; saved choices override configured defaults.

                -- =========================================================
                -- OUTPUT / SAVING / CLIPBOARD
                -- =========================================================
                save = true,                               -- Default: true. Automatically save screenshots to save_dir.
                clipboard = true,                          -- Default: true. Copy screenshots to the clipboard; uses wl-copy when available.
                show_thumbnail = true,                     -- Default: true. Display the result thumbnail after a successful capture.
                screenshot_notification = true,             -- Default: true. Show a notification after a screenshot is successfully saved.
                notification_backend = "system",           -- Default: "system". "system" uses desktop notifications; "hyprland" uses the Hyprland overlay.
                notification_title_template = "Screenshot captured", -- Default: "Screenshot captured". Screenshot notification title; supports strftime and capture metadata placeholders.
                notification_body_template = "Saved {filename} ({window_title})", -- Default: "Saved {filename} ({window_title})". Screenshot notification body; supports the same placeholders as the title.
                save_dir = "$XDG_PICTURES_DIR/Screenshots", -- Default: "$XDG_PICTURES_DIR/Screenshots". Directory where screenshots are saved.
                filename_template = "Screenshot-%Y-%m-%d-%H%M%S.png", -- Default: "Screenshot-%Y-%m-%d-%H%M%S.png". Screenshot filename template; supports strftime and window metadata placeholders.

                -- =========================================================
                -- HDR / SCREENSHOT FORMAT
                -- =========================================================
                screenshot_mode = "sdr",                  -- Default: "sdr". Default screenshot dynamic range: "sdr" or "hdr".
                show_hdr_control = true,                   -- Default: true. Display the SDR/HDR selection control when an output has HDR enabled.
                hdr_save_sdr = false,                      -- Default: false. Also save an SDR PNG alongside an HDR HEIC screenshot.
                hdr_drag_format = "heic",                  -- Default: "heic". File format used when dragging an HDR screenshot from its thumbnail: "heic" or "sdr".
                hdr_clipboard_format = "heic",             -- Default: "heic". Clipboard format for HDR screenshots: "heic" or "sdr".
                -- screenshot_format = "png",             -- Legacy default: "png". Older screenshot format setting; screenshot_mode takes precedence when configured. "png" means SDR, "heic" means HDR gain-map output.

                -- =========================================================
                -- OCR / TEXT RECOGNITION
                -- =========================================================
                ocr_mode = "capture",                  -- Default: "off". OCR editor functionality: "off", "capture" (recognize and copy all text), "text_layer" (select recognized text), or "both".
                ocr_engine = "tesseract",              -- Default: "tesseract". OCR engine: "tesseract", "paddleocr", or "command".
                ocr_languages = "eng+spa",             -- Default: "eng+chi_sim". Tesseract language expression; PaddleOCR uses its installed model's language.
                ocr_command = "",                      -- Default: "". Custom OCR command for ocr_engine = "command"; use quoted argv and {image} as the image-path placeholder. No shell evaluation.
                ocr_output = "text",                   -- Default: "text". Custom command output format: "text" copies plain text; "json" provides positioned text for selectable OCR.
                ocr_api_url = "",                      -- Default: "". PaddleOCR HTTP API endpoint; empty uses the local PaddleOCR CLI.
                ocr_api_key = "",                      -- Default: "". Optional PaddleOCR HTTP API key; stored in plain text in the Hyprland configuration.
                ocr_timeout = 30,                      -- Default: 30. OCR execution timeout in seconds; valid range 1–86400.

                -- =========================================================
                -- RECORDING: OUTPUT
                -- =========================================================
                record_save_dir = "$XDG_VIDEOS_DIR/Screenrecords", -- Default: "$XDG_VIDEOS_DIR/Screenrecords". Directory for saved recordings.
                record_filename_template = "Recording-%Y-%m-%d-%H%M%S.mp4", -- Default: "Recording-%Y-%m-%d-%H%M%S.mp4". Recording filename template using strftime.
                record_format = "mp4",                     -- Default: "mp4". Default recording container: "mp4", "mov", "webm", "mkv", "gif", "apng", or "webp".
                record_transparent_format = "webm",        -- Default: "webm". Default recording container when window_background = "transparent".
                record_fps = 60,                            -- Default: 30. Recording frames per second.
                record_fps_options = "15 24 30 60",         -- Default: "15 24 30 60". Available FPS choices displayed in the recording interface.
                record_window_fps_limit = 12,              -- Default: 12. Maximum FPS for compositor-based window recording; 0 disables the safety limit.
                record_window_real_bg_fps_limit = 8,       -- Default: 8. Additional FPS limit for window recording with window_background = "real"; 0 disables it.

                -- =========================================================
                -- RECORDING: AUDIO
                -- =========================================================
                record_audio = "system",                   -- Default: "off". Audio mode: "off", "system", "microphone", or "mix".
                record_audio_output = "auto",              -- Default: "auto". Audio output source: "auto", "default", a device name, or "window:<address>".
                record_audio_input = "default",            -- Default: "default". Microphone input device name, or "default".
                record_audio_echo_cancellation = -1,       -- Default: -1. DTLN echo cancellation: -1 automatic, 0 always off, 1 always on after validation.
                record_audio_echo_backend = "cpu",         -- Default: "cpu". Echo cancellation processing backend: "cpu" or experimental "npu".
                record_audio_mix = "voice-priority",       -- Default: "voice-priority". Audio mixing preset: "manual", "auto-balance", or "voice-priority".
                record_audio_system_gain = 0,              -- Default: 0. System audio gain in dB; range -60 to +24, with -61 meaning muted.
                record_audio_mic_gain = 0,                 -- Default: 0. Microphone gain in dB; range -60 to +24, with -61 meaning muted.

                -- =========================================================
                -- RECORDING: VIDEO ENCODING
                -- =========================================================
                record_codec = "auto",                     -- Default: "auto". Video codec family: "auto", "h264", "h265", "av1", "vp9", or "ffv1".
                record_transparent_codec = "auto",         -- Default: "auto". Codec family for transparent recordings; automatically probes alpha support.
                record_solid_alpha = false,                -- Default: false. Preserve transparent pixels outside window content when using supported formats/codecs with solid window backgrounds.
                record_preset = "veryfast",                -- Default: "veryfast". FFmpeg encoding preset used with libx264/libx264rgb.
                record_gsr_flags = "",                     -- Default: "". Additional default flags passed to gpu-screen-recorder; -w and -o are reserved.
                record_window_backend = "auto",            -- Default: "auto". Recording backend: "auto", "compositor", or "gsr-visible".
                record_max_seconds = 0,                    -- Default: 0. Automatically stop recordings after this many seconds; 0 means unlimited for normal video formats.
                record_countdown_seconds = 0,              -- Default: 0. Countdown before recording starts, in seconds; 0 disables it, maximum 60.

                -- =========================================================
                -- THUMBNAIL: BEHAVIOUR
                -- =========================================================
                thumbnail_timeout_ms = 5000,               -- Default: 5000. Automatically close the result thumbnail after this many milliseconds; 0 keeps it open.
                thumbnail_monitor = "active",              -- Default: "active". Thumbnail display: "active", "primary", "all", or a monitor name such as "DP-2".

                -- =========================================================
                -- THUMBNAIL: SIZE / POSITION / APPEARANCE
                -- =========================================================
                thumbnail_max_width = 180,                 -- Default: 180. Maximum thumbnail image width in logical pixels; clamped to 48–1024.
                thumbnail_max_height = 120,                -- Default: 120. Maximum thumbnail image height in logical pixels; clamped to 48–1024.
                thumbnail_position = "bottom_right",       -- Default: "bottom_right". Thumbnail placement: "top_left", "top_right", "bottom_left", or "bottom_right".
                thumbnail_margin = 24,                     -- Default: 24. Distance from the selected screen edges in logical pixels; clamped to 0–512.
                thumbnail_rounding = 0,                     -- Default: 0. Thumbnail image corner radius in logical pixels; clamped to 0–128.
                thumbnail_opacity = 100,                    -- Default: 100. Thumbnail opacity percentage; clamped to 0–100.
                thumbnail_border_size = 0,                 -- Default: 0. Thumbnail image border thickness in logical pixels; clamped to 0–16.
                thumbnail_border_color = "",               -- Default: "". Thumbnail border color; empty/invalid uses the default foreground color.
                thumbnail_animation = true,                -- Default: true. Enable thumbnail swipe reset and dismissal animations.

                -- =========================================================
                -- WATERMARK
                -- =========================================================
                watermark = "",                            -- Default: "". Watermark image path (PNG/JPG/JPEG) or built-in preset: "activate-linux", "hypercam2", or "hyprcam2". Empty disables it.
                watermark_position = "down-right",         -- Default: "central". Watermark placement: "up-left", "up-middle", "up-right", "left-middle", "central", "right-middle", "down-left", "down-middle", or "down-right".
                watermark_width = "20%",                   -- Default: "20%". Watermark width in pixels or percentage of screenshot width.
                watermark_offset = "0 0",                  -- Default: "0 0". Horizontal and vertical offset from watermark position; supports pixels and percentages.
              },
            },
          })

          hl.notification.create({
            text = "hyprcapture loaded",
            timeout = 3000,
            icon = "info",
            font_size = 17,
          })
        end

        -------------- Playground  --------------

        -- Bind for zooming in the cursor
        local isZoomed = false
        hl.bind(mainMod .. " + mouse:274", function()
            local factor = isZoomed and 1 or 2.5
            hl.config({cursor = {
              zoom_factor = factor,
              zoom_detached_camera = true,
              zoom_rigid = false,
              zoom_disable_aa = true,
            }})
            isZoomed = not isZoomed
        end, { mouse =  true })

        -- Sound on window close
        -- hl.on("window.close", function()
        --   hl.exec_cmd("mpv --volume=70 --directory-mode=ignore --no-video ~/.config/hypr/gunshot.mp3")
        -- end)

        -- Notify on window open
        -- hl.on("window.open", function(w)
        --   info("hello nigga, you opened " .. w.title)
        -- end)

        -- Notify screensharing
        -- hl.on("screenshare.state", function(active, _, name)
        --   if active then
        --     hl.exec_cmd("playerctl pause")
        --     info("Screenshare started: " .. name)
        --   else
        --     hl.exec_cmd("playerctl play")
        --     info("Screenshare ended")
        --   end
        -- end)

        -- function info(fmt, ...)
        --     local text = string.format(fmt, ...)
        --     hl.notification.create({
        --       text = text,
        --       font_size = 17,
        --       timeout = 3000,
        --       icon = "info"
        --     })
        -- end

        -- hl.dsp.exec_cmd("ghostty", { float=true, move={ 443, 463 }, size={ 510, 278 } } ) 
      '';
    };
  };
}
