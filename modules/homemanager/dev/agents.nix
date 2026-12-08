{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.dev.agents;
in {
  options = {
    dev.agents = {
      claude.enable = lib.mkEnableOption "Enable claude code";
      codex.enable = lib.mkEnableOption "Enable codex";
    };
  };

  config = {
    home.packages =
      lib.optionals cfg.claude.enable [pkgs.unstable.claude-code]
      ++ lib.optionals cfg.codex.enable [pkgs.unstable.codex];
  };
}
