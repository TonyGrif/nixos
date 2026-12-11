{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.display.noctalia;
  wallpaperDir = "${config.home.homeDirectory}/Pictures/Wallpapers";
in {
  imports = [
    inputs.noctalia.homeModules.default
  ];

  options = {
    display.noctalia = {
      enable = lib.mkEnableOption "Enable noctalia shell home-manager module";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.noctalia;
      systemd.enable = false;

      settings = {
        bar.main = {
          position = "top";
          start = ["launcher" "wallpaper" "clock" "timer"];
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
        plugins.enabled = ["noctalia/timer"];
        widget.timer.type = "noctalia/timer:bar";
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

    home.activation.createNoctaliaWallpaperDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
      mkdir -p ${lib.escapeShellArg wallpaperDir}
    '';
  };
}
