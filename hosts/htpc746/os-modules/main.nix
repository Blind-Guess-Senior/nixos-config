{ config, pkgs, ... }:

{
  imports = [
    ../../../common/os/nix

    # Display & Desktop
    ../../../common/os/graphics
    ./sddm
    ../../../common/os/desktop-environment/plasma6

    # nix-ld
    ../../../common/os/nix-ld/libraries/desktop.nix
    ../../../common/os/nix-ld/libraries/graphics.nix
    ../../../common/os/nix-ld/libraries/multimedia.nix

    # Application Sets
    ./os-softwares.nix
    ../../../common/os/general-softwares/utils.nix
    ../../../common/os/general-softwares/develop.nix

    # Per Application
    ../../../common/os/clamav
    ../../../common/os/calibre-web
    ../../../common/os/fonts
    ../../../common/os/git
    ../../../common/os/pipewire
    ../../../common/os/radicale
    ../../../common/os/sops-nix
    ../../../common/os/tailscale

    ./cloudflare-ddns
    ./cloudflared
    ./firefly-iii
    ./firewall
    ./forgejo
    ./hedgedoc
    ./network
    ./nginx
    ./openssh
    ./postgresql
    ./qbee
    ./transmission
    ./webhook
  ];
}
