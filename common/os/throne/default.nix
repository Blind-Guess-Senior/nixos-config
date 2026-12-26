{ lib, ... }:

{
  programs.throne = builtins.mapAttrs (_option: value: lib.mkDefault value) {
    enable = true;
    tunMode.enable = true;
  };

  networking.firewall.checkReversePath = lib.mkDefault "loose";
}
