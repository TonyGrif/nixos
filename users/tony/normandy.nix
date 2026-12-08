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
    hyprland = {
      enable = true;
      monitors = [
        {
          output = "eDP-1";
          mode = "1920x1080@60";
          position = "0x0";
          scale = 1;
        }
        {
          output = "HDMI-A-1";
          mode = "1920x1080@74.97";
          position = "1920x0";
          scale = 1;
        }
      ];
      workspaces = [
        {
          workspace = "1";
          monitor = "HDMI-A-1";
          default = true;
        }
        {
          workspace = "2";
          monitor = "HDMI-A-1";
        }
        {
          workspace = "3";
          monitor = "HDMI-A-1";
        }
        {
          workspace = "4";
          monitor = "HDMI-A-1";
        }
        {
          workspace = "5";
          monitor = "HDMI-A-1";
        }
        {
          workspace = "6";
          monitor = "HDMI-A-1";
        }
        {
          workspace = "7";
          monitor = "HDMI-A-1";
        }
        {
          workspace = "8";
          monitor = "eDP-1";
          default = true;
        }
        {
          workspace = "9";
          monitor = "eDP-1";
          default = true;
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
  };

  home.packages = with pkgs; [
    tmux
    discord
    spotify
    unstable.obsidian

    # Create separate modules
    pavucontrol
    yazi
    rofi
    wl-clipboard

    nicotine-plus
    termusic
  ];

  home = {
    file.".vimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/dotfiles/.vimrc";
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
