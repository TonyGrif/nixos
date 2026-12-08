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
      };
      initExtra = lib.optionalString (cfg.customization) "eval \"$(starship init bash)\"";
      bashrcExtra = ''
        export PATH="$HOME/.local/bin:$PATH"
      '';
    };
    programs.starship = lib.mkIf (cfg.customization) {
      enable = true;
    };
  };
}
