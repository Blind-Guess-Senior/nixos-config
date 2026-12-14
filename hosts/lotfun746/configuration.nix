# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
      "configurable-impure-env"
    ];

    # Nix channels mirror.
    substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org/"
    ];
    extra-substituters = [
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];

    # GOPROXY for root. e.g. sudo nixos-rebuild switch
    impure-env = [ "GOPROXY=https://goproxy.cn,direct" ];

    auto-optimise-store = true;
  };

  nixpkgs.config = {
    # Allow unfree software.
    allowUnfree = true;
  };

  # GOPROXY for trusted user. e.g. nix shell
  systemd.services.nix-daemon.environment.GOPROXY = "https://goproxy.cn,direct";

  # Use the GRUB 2 boot loader.
  boot.loader.grub = {
    enable = true;
    device = "/dev/disk/by-id/ata-SATA_SSD_64G_AA00000000004010078";
  };
  # boot.loader.grub.efiSupport = true;
  # boot.loader.grub.efiInstallAsRemovable = true;
  # boot.loader.efi.efiSysMountPoint = "/boot/efi";
  # Define on which hard drive you want to install Grub.
  # boot.loader.grub.device = "/dev/sda"; # or "nodev" for efi only

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "lotfun746"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  # rtl8xxxu reports ff:ff:ff:ff:ff:ff on this adapter. Set a usable MAC before NetworkManager.
  systemd.network.links."10-rtl8188eu" = {
    matchConfig = {
      Driver = "rtl8xxxu";
      Property = "ID_VENDOR_ID=0bda ID_MODEL_ID=8179 ID_SERIAL_SHORT=00E04C8188FF";
    };
    linkConfig = {
      MACAddressPolicy = "none";
      MACAddress = "02:11:22:33:44:59";
      NamePolicy = "keep kernel database onboard slot path";
      AlternativeNamesPolicy = "database onboard slot path mac";
    };
  };

  networking.networkmanager.enable = true;
  networking.networkmanager.wifi = {
    scanRandMacAddress = false;
    macAddress = "preserve";
  };

  # Set your time zone.
  time.timeZone = "Asia/Shanghai";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  programs.fish.enable = true;
  programs.zsh.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.a746 = {
    isNormalUser = true;
    home = "/home/a746";
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "torrent"
      "media"
    ];
    packages = with pkgs; [
    ];
    linger = true;

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN8CFbi2UyFQo+5E2UNtb8NhZV7BNw9C9/PgJLgLJea6 home-Blind-Guess-Senior@outlook.com"

      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMvdXT17F99RX7tRcqLhPooTCX7gSuo37CBiOoIEHHLF nix746 Blind-Guess-Senior@outlook.com"

      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA/lGlK55+Ydy66jafZmpi8+DXYK1/9BFXU2y56TyH0v Blind-Guess-Senior@outlook.com"
    ];
  };
  users.groups = {
    torrent = { };
    media = { };
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}
