{ config, ... }:

{
  imports = [ ../../../../common/os/graphics ];

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    branch = "legacy_580";

    modesetting.enable = true;

    powerManagement.enable = false;
    powerManagement.finegrained = false;

    open = false;
    nvidiaSettings = true;
  };

  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".source =
    ./50-limit-free-buffer-pool-in-wayland-compositors.json; # fix niri's vram issue when using nvidia graphics.
}
