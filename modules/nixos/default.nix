{
  imports = [
    ./display/displayManagers.nix
    ./display/desktopManagers.nix
    ./display/windowManagers.nix

    ./system/bootloaders.nix
    ./system/libvirtd.nix
    ./system/services.nix

    ./gaming/controllers.nix
    ./gaming/emulation.nix
    ./gaming/steam.nix
  ];
}
