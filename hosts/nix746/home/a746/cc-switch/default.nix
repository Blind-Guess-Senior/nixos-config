{ inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;

  ccSwitch = inputs.cc-switch-community-v4package.packages.${system}.default.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.wrapGAppsHook3 ];

    # https://github.com/dahai9/cc-switch-nix/issues/1
    installPhase =
      builtins.replaceStrings [ "CC Switch.desktop" ] [ "cc-switch.desktop" ]
        old.installPhase;
  });
in
{
  home.packages = [
    ccSwitch
  ];

  xdg.desktopEntries."cc-switch-url-handler" = {
    name = "CC Switch Patched";
    exec = "${ccSwitch}/bin/cc-switch %u";
    noDisplay = true;
    terminal = false;
    mimeType = [ "x-scheme-handler/ccswitch" ];
  };
}
