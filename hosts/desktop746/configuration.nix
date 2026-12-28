# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  ...
}:
let
  sshKeys = import ../../common/ssh-keys;
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Default kernel is recommended with NVIDIA stable drivers.
  # Switch to pkgs.linuxPackages_latest if you prefer the latest kernel.
  boot.kernelPackages = pkgs.linuxPackages;
  boot.kernelParams = [
    "usbcore.quirks=057e:2009:i" # Fix Flydigi Game Conrtoller issue.
  ];

  networking.hostName = "desktop746"; # Define your hostname.

  # Set your time zone.
  time.timeZone = "Asia/Shanghai";

  programs.fish.enable = true;

  programs.steam.enable = true;

  # Enable docker
  virtualisation.docker.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users = {
    a746 = {
      isNormalUser = true;
      home = "/home/a746";
      shell = pkgs.fish;
      extraGroups = [
        "networkmanager"
        "wheel"
        "docker"
        "audio"
        "openrazer"
        "media"
      ];
      packages = with pkgs; [
      ];

      openssh.authorizedKeys.keyFiles = sshKeys.a746;
    };
  };

  environment.variables = {
    ELECTRON_TRASH = "trash-cli";
  };

  systemd.tmpfiles.rules = [ "d /.Trash-1000 0770 root users -" ];

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "27.05"; # Did you read the comment?
}
