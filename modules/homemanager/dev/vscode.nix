{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.dev.vscode;
in {
  options = {
    dev.vscode = {
      enable = lib.mkEnableOption "Enable vscode fhs";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.vscode = {
      enable = true;
      package = pkgs.vscode.fhs;
      # profiles.default.extensions = with pkgs.vscode-extensions [];
    };
  };
}
