{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.gaming.emulation;
in {
  options = {
    gaming.emulation = {
      pcsx2.enable = lib.mkEnableOption "Enable PCSX2 (PlayStation 2)";
      rpcs3.enable = lib.mkEnableOption "Enable RPCS3 (PlayStation 3)";
    };
  };

  config = {
    environment.systemPackages =
      lib.optionals cfg.pcsx2.enable [pkgs.pcsx2]
      # Official AppImage build, from overlays/default.nix
      ++ lib.optionals cfg.rpcs3.enable [pkgs.rpcs3Official];
  };
}
