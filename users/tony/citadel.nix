{
  outputs,
  config,
  pkgs,
  ...
}: {
  imports = [
    outputs.homeManagerModules

    ../common.nix
  ];

  home = {
    username = "tony";
    homeDirectory = "/home/tony";
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user = {
      name = "TonyGrif";
      email = "TonyGriffin2000@gmail.com";
    };
  };

  browsers = {
    chromium = {
      enable = true;
      extensions = true;
    };
    firefox.enable = true;
  };

  textEditors = {
    nvim = {
      enable = true;
      pluginRequirements = true;
      lspRequirements = true;
    };
    vscode = {
      enable = true;
    };
  };

  gnome = {
    keybindings = true;
  };

  hyprland = {
    enable = true;
    monitors = [
      {
        output = "DP-3";
        mode = "3840x2160@144";
        position = "0x0";
        scale = 2;
      }
    ];
  };

  kitty = {
    enable = true;
    fontSize = 14;
    fontType = "JetBrainsMono Nerd Font Mono";
  };

  rofi = {
    enable = true;
    fontSize = 14;
    fontType = "JetBrainsMono Nerd Font Mono";
  };

  emulation.enable = true;

  coding = {
    bash = {
      enable = true;
      customization = true;
    };
    fonts = true;
    jetbrains = {
      pycharm = true;
    };
    codex.enable = true;
  };

  work.enable = true;

  programs.lazydocker.enable = true;

  home.packages = with pkgs; [
    libreoffice-fresh
    discord
    spotify
    unstable.obsidian
    zoom-us

    pavucontrol # Audio
    keymapp # ZSA keyboard flashing
    yazi # TUI File Manager
    wl-clipboard # Clip

    tmux
    unstable.uv
    conda

    termusic
    texliveFull
    nicotine-plus
  ];

  home = {
    file.".ideavimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/nixos/dots/.ideavimrc";
    file.".vimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/nixos/dots/.vimrc";
  };

  xdg = {
    enable = true;
    configFile.nvim = {
      source = config.lib.file.mkOutOfStoreSymlink "/home/tony/GriffiNvim";
      recursive = true;
    };
  };

  home.stateVersion = "24.05";
}
