{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # General
    tree-sitter

    # Runtime & Build Tools
    ## C & C++
    gnumake
    cmake
    ninja
    gdb
    cgdb

    ## Javascript
    nodejs

    ## AI Agents
    # claude-code
    codex

    # Other Tools
    gh
  ];
}
