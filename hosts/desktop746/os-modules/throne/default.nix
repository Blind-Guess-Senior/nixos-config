{ lib, pkgs, ... }:

let
  throneWrapped = pkgs.symlinkJoin {
    name = "throne-wrapped";
    paths = [ pkgs.throne ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/Throne \
        --set XDG_CURRENT_DESKTOP "niri:KDE" \
        --prefix PATH : "${lib.makeBinPath [ pkgs.kdePackages.kconfig ]}"
    '';
  };
in
{
  imports = [ ../../../../common/os/throne ];

  programs.throne = {
    package = throneWrapped;
  };
}

# Use kde's kconfig to pass proxy config to some apps
# like steam, chromium and so on.
# niri:KDE will still be treated as niri in most time
# but the KDE will allow some apps that hardcoded some
# popular desktop environment to find right proxy config
