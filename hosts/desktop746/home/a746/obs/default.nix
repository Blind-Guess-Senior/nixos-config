{ pkgs, ... }:

{
  imports = [ ../../../../../common/home/obs ];

  programs.obs-studio = {
    plugins = with pkgs.obs-studio-plugins; [
      obs-bilibili-stream
    ];
  };
}
