{
  lib,
  config,
  ...
}: let
  cfg = config.gaming;
in {
  imports = [
    ./emulation.nix
    ./steam.nix
  ];

  options = {
    gaming = {
      controllers = {
        xone.enable = lib.mkEnableOption "Enable Xbox controller support";
      };
    };
  };

  config = {
    hardware.xone.enable = cfg.controllers.xone.enable;
    hardware.xpadneo.enable = cfg.controllers.xone.enable;
  };
}
