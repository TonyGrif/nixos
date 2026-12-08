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

  home.packages = with pkgs; [
    rofi
  ];

  home.file.".vimrc".source = config.lib.file.mkOutOfStoreSymlink "/home/tony/dotfiles/.vimrc";

  home.stateVersion = "24.05";
}
