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
      retroarch.enable = lib.mkEnableOption "Enable RetroArch with selected cores";
      rpcs3.enable = lib.mkEnableOption "Enable RPCS3 (PlayStation 3)";
    };
  };

  config = {
    environment.systemPackages =
      lib.optionals cfg.pcsx2.enable [pkgs.pcsx2]
      ++ lib.optionals cfg.retroarch.enable [
        (pkgs.retroarch.withCores (cores:
          with cores; [
            sameboy # Gameboy
          ]))
      ]
      # Official prebuilt AppImage, from pkgs/rpcs3-appimage
      ++ lib.optionals cfg.rpcs3.enable [pkgs.rpcs3AppImage];
  };
}
