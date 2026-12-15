{
  inputs,
  outputs,
  ...
}: {
  imports = [
    inputs.hardware.nixosModules.lenovo-thinkpad-x1-6th-gen

    outputs.nixosModules.default

    ../common.nix
    ./hardware-configuration.nix
    ./users.nix
  ];

  networking = {
    hostName = "normandy";
    networkmanager.enable = true;
  };

  bootloaders = {
    grub = {
      enable = true;
    };
  };

  display = {
    displayManagers = {
      ly = {
        enable = true;
      };
    };

    desktopManagers = {
      gnome.enable = true;
    };

    windowManagers = {
      hyprland = {
        enable = true;
        kitty = true;
      };
    };
  };

  apps = {
    browsers = {
      chromium.enable = true;
      firefox.enable = true;
    };
  };

  virt = {
    docker.enable = true;
  };

  system.stateVersion = "24.05";
}
