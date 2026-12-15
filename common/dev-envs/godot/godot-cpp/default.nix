{ pkgs, ... }:

pkgs.mkShell {
  packages = with pkgs; [
    # Godot
    godot_4
    scons
    gdtoolkit_4

    # Cpp
    ## Gnu
    gcc
    gdb
    ## Clang
    clang
    clang-tools
    lld
    lldb

    cmake
    ninja

    pkg-config
  ];
}
