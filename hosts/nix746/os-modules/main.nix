{ pkgs, ... }:

{
  imports = [
    # Application Sets
    ./os-softwares.nix

    ../../../common/os/general-softwares/utils.nix
    ../../../common/os/general-softwares/develop.nix
    ../../../common/os/general-softwares/networking.nix

    ../../../common/os/general-softwares/desktop.nix

    # Per Application
    ../../../common/os/graphics
    ../../../common/os/display-manager/sddm
    # ../../../common/os/desktop-environment/plasma6

    ../../../common/os/bluetooth
    ../../../common/os/clamav
    ../../../common/os/clash-verge
    ../../../common/os/envfs
    ../../../common/os/fcitx5
    ../../../common/os/fonts
    ../../../common/os/git
    ../../../common/os/gnupg
    ../../../common/os/kmscon
    ../../../common/os/nix-ld
    ../../../common/os/oo7
    ../../../common/os/openssh
    ../../../common/os/printing
    ../../../common/os/sops-nix
    ../../../common/os/tailscale

    ./bluetooth
    ./clamav
    ./cloudflare-ddns
    ./fonts
    ./network
    ./postgresql
    ./sddm

    ./feilian

    ./os-dev.nix
  ];

  # Enable nix-ld
  programs.nix-ld.enable = true;

  programs.gamemode.enable = true;

  services.playerctld.enable = true;

  services.udisks2.enable = true;
  services.udev.packages = [ pkgs.libmtp ];
}
