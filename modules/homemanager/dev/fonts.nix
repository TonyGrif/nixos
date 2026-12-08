{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.dev.fonts;
in {
  options = {
    dev.fonts.enable = lib.mkEnableOption "Enable certain font packages";
  };

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;

    home.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
    ];
  };
}
