{
  lib,
  config,
  ...
}: let
  cfg = config.apps.browsers;
in {
  options = {
    apps.browsers = {
      chromium.extensions = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Chrome Web Store IDs of the extensions to install in chromium";
      };
    };
  };

  config = {
    programs.chromium = lib.mkIf (cfg.chromium.extensions != []) {
      enable = true;
      package = null; # Handled in Nix system-wide
      extensions = cfg.chromium.extensions;
    };
  };
}
