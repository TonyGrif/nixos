{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.apps.browsers;
in {
  options = {
    apps.browsers = {
      firefox.enable = lib.mkEnableOption "Enable firefox for all users";
      chromium.enable = lib.mkEnableOption "Enable chromium for all users";
    };
  };

  config = {
    programs.firefox.enable = cfg.firefox.enable;

    # programs.chromium only manages policies, it doesn't install the browser.
    environment.systemPackages = lib.optionals cfg.chromium.enable [pkgs.chromium];
  };
}
