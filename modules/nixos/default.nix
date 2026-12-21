{
  imports = [
    ./bootloaders.nix

    ./apps/browsers.nix

    ./display/displayManagers.nix
    ./display/desktopManagers.nix
    ./display/windowManagers.nix

    ./virt/docker.nix
    ./virt/libvirtd.nix

    ./gaming/controllers.nix
    ./gaming/emulation.nix
    ./gaming/heroic.nix
    ./gaming/steam.nix
  ];
}
