{
  lib,
  pkgs,
  hostinfo,
  ...
}:

let
  gpuPackages = {
    intel = with pkgs; [
      vpl-gpu-rt
      intel-media-driver
    ];
    amd = [ ];
    nvidia = with pkgs; [
      nvidia-vaapi-driver
    ];
  };
  gpu = hostinfo.hardware.gpu or null;

  gpuSysPackages = {
    intel = [ ];
    amd = [ ];
    nvidia = [ ];
  };
in
{
  hardware.graphics = {
    enable = true;
    enable32Bit = lib.mkDefault true;
    extraPackages = lib.mkIf (gpu != null) (
      gpuPackages.${gpu} or (throw "Unsupported GPU type: ${gpu}")
    );
  };

  environment.systemPackages = lib.mkIf (gpu != null) (
    with pkgs;
    [
      libva-utils
      vulkan-tools
      nvtop
    ]
    ++ gpuSysPackages.${gpu}
  );
}
