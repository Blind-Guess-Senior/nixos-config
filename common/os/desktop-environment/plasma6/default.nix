{ lib, pkgs, ... }:

{
  # TODO: move to user space
  services.desktopManager = {
    plasma6 = {
      enable = true;
    };
  };

  programs.kde-pim = lib.mkOverride 500 {
    enable = false;
  };

  environment.systemPackages = with pkgs; [
    kdePackages.sddm-kcm
  ];
}
