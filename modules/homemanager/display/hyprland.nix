{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.display.hyprland;
  noctaliaCmd = lib.getExe config.programs.noctalia.package;
  rofiCmd = lib.getExe config.programs.rofi.finalPackage;
  wpctl = lib.getExe' pkgs.wireplumber "wpctl";
  playerctl = lib.getExe pkgs.playerctl;
  xrdb = lib.getExe' pkgs.xorg.xrdb "xrdb";

  # Helpers for Hyprland's Lua config
  lua = lib.generators.mkLuaInline;
  toLua = lib.generators.toLua {multiline = false;};
  dsp = name: args: lua "hl.dsp.${name}(${lib.optionalString (args != null) (toLua args)})";
  exec = dsp "exec_cmd";
  bindWith = opts: keys: dispatcher: {_args = [keys dispatcher opts];};
  bind = keys: dispatcher: {_args = [keys dispatcher];};
  bindLocked = bindWith {locked = true;};
  bindLockedRepeat = bindWith {
    locked = true;
    repeating = true;
  };
  bindMouse = bindWith {mouse = true;};
  mod = "SUPER";

  # Windows allowed to switch the monitor into HDR when fullscreen. Each entry
  # is a regex that must match the whole window class.
  # TODO: add Jellyfin's window class here once it is installed on this system.
  hdrClasses = [
    "steam_app_.*" # Proton games
    "(?i:gamescope)"
    "(?i:.*pcsx2.*)"
    "(?i:.*retroarch.*)"
    "(?i:.*rpcs3.*)"
  ];

  startupCommands = [
    noctaliaCmd
    # force_zero_scaling (below) stops Hyprland from scaling XWayland
    # clients, which fixes games being capped at a downscaled logical
    # resolution, but leaves XWayland with no DPI awareness at all, so
    # X11/XWayland apps (e.g. Steam) default to 96 DPI and render
    # microscopically on a 4k panel. Xft.dpi is the one DPI signal
    # XWayland/X11 clients read uniformly, so set it to match the
    # monitor scale: 96 * scale (e.g. 192 at 2x).
    "sh -c 'echo \"Xft.dpi: ${toString cfg.xwaylandDpi}\" | ${xrdb} -merge -'"
  ];
in {
  options = {
    display.hyprland = {
      enable = lib.mkEnableOption "Enable hyprland home-manager module";
      monitors = lib.mkOption {
        type = lib.types.listOf (lib.types.attrsOf lib.types.anything);
        default = [];
        description = "Hyprland monitors, each passed to hl.monitor (output, mode, position, scale)";
      };
      workspaces = lib.mkOption {
        type = lib.types.listOf (lib.types.attrsOf lib.types.anything);
        default = [];
        description = "Hyprland workspace rules, each passed to hl.workspace_rule (e.g. { workspace = \"1\"; monitor = \"HDMI-A-1\"; default = true; })";
      };
      xwaylandDpi = lib.mkOption {
        type = lib.types.int;
        default = 96;
        description = "Xft.dpi for XWayland apps, normally 96 times the monitor scale";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # Portals are configured at the NixOS (system) level for both GNOME and Hyprland.
    # Disable HM's portal module to avoid duplicate user portal configuration/warnings.
    xdg.portal.enable = lib.mkForce false;

    # The keybinds below launch rofi and noctalia, so make sure both modules are on.
    display.noctalia.enable = lib.mkDefault true;
    display.rofi.enable = lib.mkDefault true;

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua"; # Hyprland 0.57 no longer reads hyprland.conf
      package = null; # installed at system level via display.windowManagers.hyprland

      settings = {
        on._args = [
          "hyprland.start"
          (lua ''
            function()
            ${lib.concatMapStringsSep "\n" (cmd: "  hl.exec_cmd(${toLua cmd})") startupCommands}
            end'')
        ];

        monitor = cfg.monitors;
        workspace_rule = cfg.workspaces;

        # With cm_auto_hdr on, Hyprland advertises HDR to fullscreen windows, and
        # Chromium/Electron apps take it up even for SDR content, which blanks
        # the screen while the monitor switches modes. Limit it to hdrClasses.
        window_rule = [
          {
            name = "no-auto-hdr-except-games";
            match.class = "negative:${lib.concatStringsSep "|" hdrClasses}";
            no_auto_hdr = true;
          }
        ];

        config = {
          xwayland = {
            force_zero_scaling = true;
          };

          input = {
            kb_layout = "us";
            follow_mouse = 1;
            touchpad = {
              natural_scroll = true;
            };
          };

          cursor = {
            inactive_timeout = 5;
          };

          render = {
            cm_auto_hdr = 1; # restricted by the no-auto-hdr-except-games rule
          };

          general = {
            gaps_in = 4;
            gaps_out = 8;
            border_size = 3;
            layout = "dwindle";
          };

          decoration = {
            rounding = 8;
            blur = {
              enabled = true;
              size = 6;
              passes = 2;
            };
          };

          animations = {
            enabled = true;
          };

          dwindle = {
            preserve_split = true;
          };
        };

        bind =
          [
            # Launchers
            (bind "${mod} + Space" (exec "kitty"))
            (bind "${mod} + D" (exec "${rofiCmd} -show drun"))
            (bind "${mod} + minus" (exec "${noctaliaCmd} msg panel-toggle launcher"))
            (bind "${mod} + SHIFT + S" (exec "${noctaliaCmd} msg settings-toggle"))
            (bind "${mod} + C" (exec "${noctaliaCmd} msg panel-toggle control-center"))
            (bind "${mod} + N" (exec "${noctaliaCmd} msg panel-toggle control-center notifications"))
            (bind "${mod} + SHIFT + N" (exec "${noctaliaCmd} msg notification-dnd-toggle"))
            #(bind "${mod} + CTRL + N" (exec "${noctaliaCmd} msg notification-clear-active"))
            (bind "${mod} + CTRL + N" (exec "${noctaliaCmd} msg notification-clear-history"))
            (bind "${mod} + M" (exec "${noctaliaCmd} msg panel-toggle session"))
            (bind "${mod} + W" (exec "${noctaliaCmd} msg panel-toggle wallpaper"))
            (bind "${mod} + T" (exec "${noctaliaCmd} msg panel-toggle noctalia/timer:panel"))
            (bind "${mod} + CTRL + T" (exec "${noctaliaCmd} msg plugin noctalia/timer:timer all cancel"))
            (bind "${mod} + Q" (dsp "window.close" null))
            (bind "${mod} + F" (dsp "window.fullscreen" null))
            (bind "${mod} + V" (dsp "window.float" {action = "toggle";}))

            # Screenshot
            (bind "${mod} + P" (exec "${noctaliaCmd} msg screenshot-fullscreen"))
            (bind "${mod} + CTRL + P" (exec "${noctaliaCmd} msg screenshot-region"))

            # Audio
            (bindLockedRepeat "XF86AudioRaiseVolume" (exec "${wpctl} set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"))
            (bindLockedRepeat "XF86AudioLowerVolume" (exec "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
            (bindLocked "XF86AudioMute" (exec "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"))
            (bindLocked "XF86AudioMicMute" (exec "${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
            (bindLocked "XF86AudioPlay" (exec "${playerctl} play-pause"))
            (bindLocked "XF86AudioPause" (exec "${playerctl} play-pause"))
            (bindLocked "XF86AudioNext" (exec "${playerctl} next"))
            (bindLocked "XF86AudioPrev" (exec "${playerctl} previous"))
            (bindLocked "XF86AudioRepeat" (exec "${playerctl} loop Track"))

            # Move/resize windows by dragging
            (bindMouse "${mod} + mouse:272" (dsp "window.drag" null))
            (bindMouse "${mod} + mouse:273" (dsp "window.resize" null))
          ]
          # Focus, move and resize windows with vim keys
          ++ lib.concatMap ({
            key,
            direction,
            x,
            y,
          }: [
            (bind "${mod} + ${key}" (dsp "focus" {inherit direction;}))
            (bind "${mod} + SHIFT + ${key}" (dsp "window.move" {inherit direction;}))
            (bind "${mod} + CTRL + ${key}" (dsp "window.resize" {
              inherit x y;
              relative = true;
            }))
          ]) [
            {
              key = "H";
              direction = "left";
              x = -40;
              y = 0;
            }
            {
              key = "L";
              direction = "right";
              x = 40;
              y = 0;
            }
            {
              key = "K";
              direction = "up";
              x = 0;
              y = -40;
            }
            {
              key = "J";
              direction = "down";
              x = 0;
              y = 40;
            }
          ]
          # Workspaces
          ++ lib.concatMap (i: [
            (bind "${mod} + ${toString i}" (dsp "focus" {workspace = i;}))
            (bind "${mod} + SHIFT + ${toString i}" (dsp "window.move" {workspace = i;}))
          ]) (lib.range 1 9);
      };
    };
  };
}
