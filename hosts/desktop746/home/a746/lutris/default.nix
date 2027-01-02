{ inputs, pkgs, ... }:

let 
  dwproton = inputs.dwproton.packages.${pkgs.stdenv.hostPlatform.system}.dw-proton ;
in 
{
  imports = [ ../../../../../common/home/lutris ];

  programs.lutris = {
    protonPackages = with pkgs; [
      inputs.dwproton.packages.${pkgs.stdenv.hostPlatform.system}.dw-proton # dwproton for China online game
    ];
  };

  xdg.dataFile."lutris/runners/wine/dwproton-latest".source = dwproton.steamcompattool;
}
