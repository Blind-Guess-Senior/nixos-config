{ pkgs, ... }:

pkgs.mkShell {
  packages = with pkgs; [
    # Godot
    godot_4_7
    scons
    gdtoolkit_4
    python3 # godot needs python3 to generate cpp bind files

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
    ccache

    pkg-config

    git
    wget
  ];

  shellHook = ''
    export LD_LIBRARY_PATH="${
      pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]
    }:''${LD_LIBRARY_PATH:-}"
  '';

}
