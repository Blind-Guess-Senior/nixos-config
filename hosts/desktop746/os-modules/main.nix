{ pkgs, ... }:

{
  imports = [
    ../../../common/os/nix

    # Display & Desktop
    ./graphics
    ./sddm

    # nix-ld
    ../../../common/os/nix-ld/libraries/gaming.nix
    ../../../common/os/nix-ld/libraries/X11.nix

    # Application Sets
    ./os-softwares.nix
    ../../../common/os/general-softwares/utils.nix
    ../../../common/os/general-softwares/develop.nix
    ../../../common/os/general-softwares/networking.nix
    ../../../common/os/general-softwares/desktop.nix

    # Per Application
    # ../../../common/os/clamav
    # ../../../common/os/clash-verge
    ../../../common/os/envfs
    ../../../common/os/git
    ../../../common/os/gnupg
    ../../../common/os/gpu-screen-recorder
    ../../../common/os/kmscon
    ../../../common/os/oo7
    ../../../common/os/openssh
    ../../../common/os/pipewire
    ../../../common/os/printing
    ../../../common/os/sops-nix
    ../../../common/os/tailscale
    ../../../common/os/throne

    ./bluetooth
    ./cloudflare-ddns
    ./disks
    ./fonts
    ./network
    ./openrazer
    ./steam
    ./tablet
    ./throne
  ];

  programs.gamemode.enable = true;

  services.playerctld.enable = true;

  services.udisks2.enable = true;
  services.udev.packages = [ pkgs.libmtp ];

  services.flatpak.enable = true;
}
