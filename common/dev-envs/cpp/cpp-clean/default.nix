{ pkgs, ... }:

pkgs.mkShell {
  packages = with pkgs; [
    gcc
    clang
    cmake
    ninja
    pkg-config
  ];
}
