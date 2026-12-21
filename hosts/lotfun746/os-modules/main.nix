{ config, pkgs, ... }:

{
  imports = [
    ../../../common/os/nix

    # nix-ld
    ../../../common/os/nix-ld

    # Application Sets
    ./os-softwares.nix
    ../../../common/os/general-softwares/base.nix
    ../../../common/os/general-softwares/utils.nix

    # Per Application
    ../../../common/os/fonts
    ../../../common/os/git
    ../../../common/os/openssh
    ../../../common/os/sops-nix

    ./cloudflare-ddns
  ];
}
