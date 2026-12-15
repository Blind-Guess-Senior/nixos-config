{ config, pkgs, ... }:

{
  imports = [
    ./os-softwares.nix
    ../../../common/os/general-softwares/utils.nix
    ../../../common/os/general-softwares/develop.nix

    ../../../common/os/graphics
    ../../../common/os/display-manager/sddm
    ../../../common/os/desktop-environment/plasma6

    ../../../common/os/nix-ld/libraries/desktop.nix
    ../../../common/os/nix-ld/libraries/graphics.nix
    ../../../common/os/nix-ld/libraries/multimedia.nix

    ../../../common/os/clamav
    ../../../common/os/calibre-web
    ../../../common/os/firefly-iii
    ../../../common/os/fonts
    ../../../common/os/forgejo
    ../../../common/os/git
    ../../../common/os/hedgedoc
    ../../../common/os/openssh
    ../../../common/os/pipewire
    ../../../common/os/postgresql
    ../../../common/os/radicale
    ../../../common/os/sops-nix
    ../../../common/os/tailscale

    ./cloudflare-ddns
    ./cloudflared
    ./firefly-iii
    ./firewall
    ./forgejo
    ./hedgedoc
    ./sddm
    ./network
    ./nginx
    ./openssh
    ./postgresql
    ./qbee
    ./transmission
    ./webhook
  ];
}
