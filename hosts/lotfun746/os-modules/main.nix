{ config, pkgs, ... }:

{
  imports = [
    ./os-softwares.nix
    ../../../common/os/general-softwares/base.nix
    ../../../common/os/general-softwares/utils.nix

    # ../../../common/os/fonts
    ../../../common/os/git
    ../../../common/os/openssh
    # ../../../common/os/sops-nix
  ];

  # Enable nix-ld
  programs.nix-ld.enable = true;
}
