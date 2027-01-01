{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./common.nix
  ];

  display.hyprland = {
    monitors = [
      {
        output = "DP-3";
        mode = "3840x2160@144";
        position = "0x0";
        scale = 2;
      }
    ];
    xwaylandDpi = 192;
  };

  dev.agents.pi.enable = true;

  apps.llm = {
    enable = true;
    acceleration = "rocm";
    contextLength = 32768;
    webui.enable = true;
  };

  archiving.archivebox.enable = true;

  programs.lazydocker.enable = true;

  home.packages = with pkgs; [
    zoom-us

    keymapp # ZSA keyboard flashing

    unstable.uv
    conda
    texliveFull
    zathura
    sioyek
  ];

  home.file.".vimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/nixos/dots/.vimrc";

  home.stateVersion = "24.05";
}
