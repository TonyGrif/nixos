{
  pkgs,
  config,
  ...
}: let
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in {
  users.users.tony = {
    isNormalUser = true;
    extraGroups = ifTheyExist [
      "docker"
      "libvirtd"
      "networkmanager"
      "wheel"
      "input"
      "video"
      "render"
    ];
    packages = [pkgs.home-manager];
  };

  # Set the password by hand after the first rebuild: `sudo passwd leyda`
  users.users.leyda = {
    isNormalUser = true;
    description = "Leyda";
    extraGroups = ifTheyExist [
      "networkmanager"
    ];
    packages = [pkgs.home-manager];
  };
}
