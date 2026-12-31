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
      pi.enable = lib.mkEnableOption "Enable pi";
    };
  };

  config = {
    home.packages =
      lib.optionals cfg.claude.enable [pkgs.unstable.claude-code]
      ++ lib.optionals cfg.codex.enable [pkgs.unstable.codex]
      ++ lib.optionals cfg.pi.enable [pkgs.unstable.pi-coding-agent];
  };
}
