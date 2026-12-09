# Packages defined in this repo. Exposed through
# overlays.additions as pkgs.<name> and through the flake's packages output.
pkgs: {
  # Official prebuilt RPCS3 AppImage, wrapped for NixOS
  rpcs3AppImage = pkgs.callPackage ./rpcs3-appimage {};
}
