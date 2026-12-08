{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.hyprland;
  noctalia = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.noctalia;
  noctaliaCmd = lib.getExe noctalia;
  rofiCmd = lib.getExe config.programs.rofi.finalPackage;
  wpctl = lib.getExe' pkgs.wireplumber "wpctl";
  playerctl = lib.getExe pkgs.playerctl;
  xrdb = lib.getExe' pkgs.xorg.xrdb "xrdb";
  wallpaperDir = "${config.home.homeDirectory}/Pictures/Wallpapers";
in {
  imports = [
    inputs.noctalia.homeModules.default
  ];

  options = {
    hyprland = {
      enable = lib.mkEnableOption "Enable hyprland home-manager module";
      monitors = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["DP-3, 3840x2160@144, 0x0, 1"];
        description = "Hyprland monitor configuration strings (name, resolution@hz, position, scale)";
      };
      workspaces = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Hyprland workspace rules (e.g. \"1, monitor:HDMI-A-1, default:true\")";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # Portals are configured at the NixOS (system) level for both GNOME and Hyprland.
    # Disable HM's portal module to avoid duplicate user portal configuration/warnings.
    xdg.portal.enable = lib.mkForce false;

    programs.noctalia = {
      enable = true;
      package = noctalia;
      systemd.enable = false;

      settings = {
        bar.main = {
          position = "top";
          start = ["launcher" "wallpaper" "clock"];
          center = ["workspaces"];
          end = [
            "media"
            "tray"
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "control-center"
            "session"
          ];
        };
        widget.clock.format = "{:%a %b %d  %H:%M}";
        # Noctalia has no toggle for the urgent (red) workspace highlight, so
        # render urgent workspaces with the normal occupied color instead.
        widget.workspaces.urgent_color = "secondary";
        shell.screenshot = {
          save_to_file = true;
          directory = "${config.home.homeDirectory}/Pictures/Screenshots";
          copy_to_clipboard = true;
        };
        wallpaper = {
          enabled = true;
          directory = wallpaperDir;
        };
        notification = {
          filter_order = ["claude-code"];
          # Claude Code notifies through kitty with the summary "Claude Code"
          filter.claude-code = {
            enabled = true;
            match = "kitty";
            match_content = "^Claude Code$";
            show_toast = false;
            save_history = false;
            play_sound = false;
          };
        };
      };
    };

    # $mod, D launches rofi, so make sure the rofi module is on.
    rofi.enable = lib.mkDefault true;

    home.activation.createNoctaliaWallpaperDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
      mkdir -p ${lib.escapeShellArg wallpaperDir}
    '';

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "hyprlang";
      package = null; # installed at system level via display.windowManagers.hyprland

      settings = {
        exec-once = [
          noctaliaCmd
          # force_zero_scaling (below) stops Hyprland from scaling XWayland
          # clients, which fixes games being capped at a downscaled logical
          # resolution, but leaves XWayland with no DPI awareness at all, so
          # X11/XWayland apps (e.g. Steam) default to 96 DPI and render
          # microscopically on a 4k panel. Xft.dpi is the one DPI signal
          # XWayland/X11 clients read uniformly, so set it to match the
          # monitor scale (2x): 96 * 2 = 192.
          "sh -c 'echo \"Xft.dpi: 192\" | ${xrdb} -merge -'"
        ];

        monitor = cfg.monitors;
        workspace = cfg.workspaces;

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

        "$mod" = "SUPER";

        bind = [
          # Launchers
          "$mod, Space, exec, kitty"
          "$mod, D, exec, ${rofiCmd} -show drun"
          "$mod, minus, exec, ${noctaliaCmd} msg panel-toggle launcher"
          "$mod SHIFT, S, exec, ${noctaliaCmd} msg settings-toggle"
          "$mod, C, exec, ${noctaliaCmd} msg panel-toggle control-center"
          "$mod, N, exec, ${noctaliaCmd} msg panel-toggle control-center notifications"
          "$mod SHIFT, N, exec, ${noctaliaCmd} msg notification-dnd-toggle"
          #"$mod CTRL, N, exec, ${noctaliaCmd} msg notification-clear-active"
          "$mod CTRL, N, exec, ${noctaliaCmd} msg notification-clear-history"
          "$mod, M, exec, ${noctaliaCmd} msg panel-toggle session"
          "$mod, W, exec, ${noctaliaCmd} msg panel-toggle wallpaper"
          "$mod, Q, killactive"
          "$mod, F, fullscreen"
          "$mod, V, togglefloating"

          # Focus
          "$mod, H, movefocus, l"
          "$mod, L, movefocus, r"
          "$mod, K, movefocus, u"
          "$mod, J, movefocus, d"

          # Move windows
          "$mod SHIFT, H, movewindow, l"
          "$mod SHIFT, L, movewindow, r"
          "$mod SHIFT, K, movewindow, u"
          "$mod SHIFT, J, movewindow, d"

          # Resize windows
          "$mod CTRL, H, resizeactive, -40 0"
          "$mod CTRL, L, resizeactive, 40 0"
          "$mod CTRL, K, resizeactive, 0 -40"
          "$mod CTRL, J, resizeactive, 0 40"

          # Workspaces
          "$mod, 1, workspace, 1"
          "$mod, 2, workspace, 2"
          "$mod, 3, workspace, 3"
          "$mod, 4, workspace, 4"
          "$mod, 5, workspace, 5"
          "$mod, 6, workspace, 6"
          "$mod, 7, workspace, 7"
          "$mod, 8, workspace, 8"
          "$mod, 9, workspace, 9"

          "$mod SHIFT, 1, movetoworkspace, 1"
          "$mod SHIFT, 2, movetoworkspace, 2"
          "$mod SHIFT, 3, movetoworkspace, 3"
          "$mod SHIFT, 4, movetoworkspace, 4"
          "$mod SHIFT, 5, movetoworkspace, 5"
          "$mod SHIFT, 6, movetoworkspace, 6"
          "$mod SHIFT, 7, movetoworkspace, 7"
          "$mod SHIFT, 8, movetoworkspace, 8"
          "$mod SHIFT, 9, movetoworkspace, 9"

          # Screenshot
          "$mod, P, exec, ${noctaliaCmd} msg screenshot-fullscreen"
          "$mod CTRL, P, exec, ${noctaliaCmd} msg screenshot-region"
        ];

        bindel = [
          # Audio
          ", XF86AudioRaiseVolume, exec, ${wpctl} set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioLowerVolume, exec, ${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ];

        bindl = [
          # Audio
          ", XF86AudioMute, exec, ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"
          ", XF86AudioMicMute, exec, ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
          ", XF86AudioPlay, exec, ${playerctl} play-pause"
          ", XF86AudioPause, exec, ${playerctl} play-pause"
          ", XF86AudioNext, exec, ${playerctl} next"
          ", XF86AudioPrev, exec, ${playerctl} previous"
          ", XF86AudioRepeat, exec, ${playerctl} loop Track"
        ];

        bindm = [
          "$mod, mouse:272, movewindow"
          "$mod, mouse:273, resizewindow"
        ];
      };
    };
  };
}
