{
  lib,
  config,
  ...
}: let
  cfg = config.gaming.controllers;
in {
  options = {
    gaming.controllers = {
      xone.enable = lib.mkEnableOption "Enable Xbox controller support";
    };
  };

  config = {
    hardware.xone.enable = cfg.xone.enable;
    hardware.xpadneo.enable = cfg.xone.enable;
  };
}
