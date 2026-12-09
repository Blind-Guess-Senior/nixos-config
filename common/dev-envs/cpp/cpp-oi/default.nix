{ pkgs, ... }:

pkgs.mkShell {
  packages = with pkgs; [
    gcc
    clang
    pkg-config
  ];
}
