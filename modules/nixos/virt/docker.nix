{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.virt.docker;
in {
  options = {
    virt.docker.enable = lib.mkEnableOption "Enable Docker service for users in Docker group";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      package = pkgs.docker_29;
      rootless = {
        enable = true;
        package = pkgs.docker_29;
        setSocketVariable = true;
      };
    };
  };
}
