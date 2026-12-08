{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.apps.browsers;
in {
  options = {
    apps.browsers = {
      firefox = {
        enable = lib.mkEnableOption "Enable firefox module";
      };
      chromium = {
        enable = lib.mkEnableOption "Enable chromium module";
        extensions = lib.mkEnableOption "Enable extensions for chromium";
      };
    };
  };

  config = {
    programs = {
      firefox = {
        enable = cfg.firefox.enable;
        configPath = ".mozilla/firefox";
        # Required for Wayland screen sharing (PipeWire screencast).
        package = pkgs.firefox;
      };
      chromium = lib.mkIf (cfg.chromium.enable) {
        enable = true;
        extensions = lib.mkIf (cfg.chromium.extensions) [
          "dbepggeogbaibhgnhhndojpepiihcmeb"
        ];
      };
    };
  };
}
