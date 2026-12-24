{
  inputs,
  outputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.hardware.nixosModules.common-cpu-amd
    inputs.hardware.nixosModules.common-gpu-amd
    inputs.hardware.nixosModules.common-pc-ssd

    inputs.artcraft.nixosModules.default
    outputs.nixosModules.default

    ../common.nix
    ./hardware-configuration.nix
    ./users.nix
  ];

  networking = {
    hostName = "citadel";
    networkmanager.enable = true;
  };

  bootloaders = {
    grub = {
      enable = true;
      dualboot = true;
    };
  };

  display = {
    displayManagers = {
      gdm = {
        enable = true;
        suspend = false;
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
    libvirtd.enable = true;
  };

  gaming = {
    steam.enable = true;
    heroic.enable = true;
    emulation = {
      pcsx2.enable = true;
      retroarch.enable = true;
      rpcs3.enable = true;
    };
    controllers = {
      xone.enable = true;
    };
  };

  # Udev rules for flashing the ZSA Voyager
  hardware.keyboard.zsa.enable = true;

  # ROCm compute for the RX 6800 XT (gfx1030)
  hardware.amdgpu.opencl.enable = true;
  systemd.tmpfiles.rules = [
    "L+ /opt/rocm/hip - - - - ${pkgs.rocmPackages.clr}"
  ];

  environment.systemPackages = with pkgs; [
    rocmPackages.rocminfo
    rocmPackages.rocm-smi
  ];

  programs.artcraft = {
    enable = true;
    apps = [ "photocraft" "vectorcraft" "pdfcraft" "designcraft" ];
    linkFonts = true;
  };

  system.stateVersion = "24.05";
}
