{ pkgs, ... }:

pkgs.mkShell {
  packages = with pkgs; [
    gcc
    clang

    clang-tools
    lldb
    hyperfine

    pkg-config
  ];

  shellHook = ''
    ulimit -S -s 262144
  '';
}
