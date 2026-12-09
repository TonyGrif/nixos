{
  outputs,
  config,
  pkgs,
  ...
}: {
  imports = [
    outputs.homeModules.default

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

  apps = {
    browsers = {
      chromium = {
        enable = true;
        extensions = true;
      };
      firefox.enable = true;
    };
    work.enable = true;
  };

  dev = {
    agents = {
      claude.enable = true;
      codex.enable = true;
    };
    bash = {
      enable = true;
      customization = true;
    };
    fonts.enable = true;
    neovim = {
      enable = true;
      pluginRequirements = true;
      lspRequirements = true;
    };
    vscode.enable = true;
  };

  display = {
    hyprland.enable = true;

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
  };

  home.packages = with pkgs; [
    discord
    spotify
    unstable.obsidian

    pavucontrol # Audio
    yazi # TUI File Manager
    wl-clipboard # Clip
    tmux

    termusic
    nicotine-plus
  ];

  xdg = {
    enable = true;
    configFile.nvim = {
      source = config.lib.file.mkOutOfStoreSymlink "/home/tony/GriffiNvim";
      recursive = true;
    };
  };
}
