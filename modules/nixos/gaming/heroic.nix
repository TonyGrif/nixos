{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.gaming.heroic;
in {
  options = {
    gaming.heroic.enable = lib.mkEnableOption "Enable Heroic (GOG and Epic Games)";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      # Heroic runs in an FHS sandbox, so gamescope has to be added inside it
      (pkgs.heroic.override {
        extraPkgs = pkgs: [pkgs.gamescope];
      })
    ];
  };
}
