{
  lib,
  config,
  ...
}: let
  cfg = config.dev.bash;
in {
  options = {
    dev.bash = {
      enable = lib.mkEnableOption "Enable bash program";
      customization = lib.mkEnableOption "Enable bash shell customizations";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.bash = {
      enable = true;
      shellAliases = {
        gs = "git status";
        gl = "git log";
        n = "nvim";
      };
      initExtra = lib.optionalString (cfg.customization) ''
        fastfetch
      '';
      bashrcExtra = ''
        export PATH="$HOME/.local/bin:$PATH"
      '';
    };
    programs.fastfetch = lib.mkIf (cfg.customization) {
      enable = true;
      # Leaves out "packages", which is slow with a large nix store profile.
      # "wm" is also slow, so it goes last to not hold up the other lines.
      settings.modules = [
        "title"
        "separator"
        "os"
        "host"
        "kernel"
        "uptime"
        "shell"
        "display"
        "terminal"
        "cpu"
        "gpu"
        "memory"
        "swap"
        "disk"
        "localip"
        "battery"
        "locale"
        "wm"
        "break"
        "colors"
      ];
    };
    programs.starship = lib.mkIf (cfg.customization) {
      enable = true;
    };
  };
}
