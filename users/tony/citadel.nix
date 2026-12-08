{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./common.nix
  ];

  display.hyprland.monitors = [
    {
      output = "DP-3";
      mode = "3840x2160@144";
      position = "0x0";
      scale = 2;
    }
  ];

  programs.lazydocker.enable = true;

  home.packages = with pkgs; [
    libreoffice-fresh
    zoom-us

    keymapp # ZSA keyboard flashing

    unstable.uv
    conda
    texliveFull
  ];

  home.file = {
    ".ideavimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/nixos/dots/.ideavimrc";
    ".vimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/nixos/dots/.vimrc";
  };

  home.stateVersion = "24.05";
}
