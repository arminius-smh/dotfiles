{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.catppuccin.nixosModules.catppuccin
    ./hardware-configuration.nix
    ../../private
    ../../nixos
  ];

  catppuccin = {
    flavor = "mocha";
    accent = "mauve";
    autoEnable = false;
    enable = true;
    grub = {
      enable = true;
    };
  };

  fileSystems = {
    "/" = {
      options = [
        "noatime"
        "nodiratime"
      ];
    };
  };

  environment = {
    sessionVariables = {
      # Hint electron apps to use wayland
      NIXOS_OZONE_WL = "1";
    };
    systemPackages = with pkgs; [
      nfs-utils
      eza
      fastfetch
      gtrash
    ];
  };

  virtualisation = {
    virtualbox = {
      host.enable = true;
    };

    libvirtd = {
      enable = true;
      onBoot = "ignore";
      onShutdown = "shutdown";
      qemu = {
        vhostUserPackages = [ pkgs.virtiofsd ];
      };
    };
    docker = {
      enable = true;
    };
  };

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    extraModulePackages = with config.boot.kernelPackages; [
      v4l2loopback
    ];
    kernelModules = [ "v4l2loopback" ];

    tmp = {
      cleanOnBoot = true;
    };
    plymouth = {
      enable = true;
      theme = "rings";
      themePackages = with pkgs; [
        (adi1090x-plymouth-themes.override {
          selected_themes = [ config.boot.plymouth.theme ];
        })
      ];
    };
    consoleLogLevel = 0;
    kernelParams = [
      "video=1920x1080"
      "boot.shell_on_fail"
      "plymouth.use-simpledrm"
      # Silent Boot
      # https://wiki.nixos.org/wiki/Plymouth
      # https://wiki.archlinux.org/title/Silent_boot
      "splash"
      "quiet"
      "loglevel=3"
      "systemd.show_status=auto"
      "rd.udev.log_level=3"
    ];
    loader = {
      timeout = 1;
      grub = {
        enable = true;
        memtest86 = {
          enable = true;
        };
        efiInstallAsRemovable = true;
        configurationLimit = 25;
        useOSProber = false;
        efiSupport = true;
        device = "nodev";
        gfxmodeEfi = "1920x1080";
      };

      efi = {
        canTouchEfiVariables = false;
      };
    };
    supportedFilesystems = [ "ntfs" "nfs" ];
  };

  hardware = {
    opentabletdriver.enable = true;
    enableAllFirmware = true;
    amdgpu = {
      opencl = {
        enable = true;
      };
    };

    logitech = {
      wireless = {
        enable = true;
      };
    };

    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    uinput = {
      enable = true;
    };

    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };

  system = {
    stateVersion = "24.11";
  };

  cave = {
    time.enable = true;
    console.enable = true;
    fonts.enable = true;
    i18n.enable = true;
    networking.enable = true;
    nix.enable = true;
    nixpkgs = {
      enable = true;
      overlays = {
        adi1090x-plymouth-themes.enable = true;
        firefox-addons.enable = true;
      };
    };
    security.enable = true;
    swapDevices.enable = true;
    users.enable = true;
    xdg.enable = true;
    services = {
      avahi.enable = true;
      cockpit.enable = true;

      udev = {
        enable = true;
        wii.enable = true;
        gamecube.enable = true;
        trezor-suite.enable = true;
        wifi-stick.enable = true;
        platform-io.enable = true;
      };

      blueman.enable = true;
      dbus.enable = true;
      envfs.enable = true;
      flatpak.enable = true;
      fstrim.enable = true;
      getty.enable = true;
      gvfs.enable = true;
      openssh.enable = true;
      pipewire.enable = true;
      printing.enable = true;
      sunshine.enable = true;
      tumbler.enable = true;
      udisks2.enable = true;
      xserver.enable = true;
    };
    programs = {
      gamemode.enable = true;
      solaar.enable = true;
      steam.enable = true;
      gdk-pixbuf.enable = true;
      niri.enable = true;
      uwsm.enable = true;
      thunar.enable = true;

      appimage.enable = true;
      dconf.enable = true;
      git.enable = true;
      gnupg.enable = true;
      neovim.enable = true;
      nix-ld.enable = true;
      virt-manager.enable = true;
      zsh.enable = true;
    };
  };
}
