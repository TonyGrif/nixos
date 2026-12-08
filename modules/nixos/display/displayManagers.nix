{
  lib,
  config,
  ...
}: let
  cfg = config.display.displayManagers;
in {
  options = {
    display.displayManagers = {
      gdm = {
        enable = lib.mkEnableOption "Enable gdm module";
        suspend = lib.mkOption {
          type = lib.types.bool;
          description = "Determine if gdm will auto suspend on inactivity";
          default = true;
        };
      };
      ly = {
        enable = lib.mkEnableOption "Enable ly module";
      };
    };
  };

  config = {
    services = {
      displayManager = {
        gdm = lib.mkIf (cfg.gdm.enable) {
          enable = true;
          autoSuspend = cfg.gdm.suspend;
        };
        ly = lib.mkIf (cfg.ly.enable) {
          enable = true;
        };
      };
    };
  };
}
