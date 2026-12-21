{ lib, pkgs, ... }:

{
  imports = [ ../../../../common/os/display-manager/sddm ];

  services.displayManager = {
    sessionPackages = [ pkgs.niri ];

    defaultSession = lib.mkForce "niri";
  };
}
