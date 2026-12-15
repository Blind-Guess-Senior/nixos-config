{ pkgs, ... }:

{
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      # System utilities
      coreutils
      pciutils

      # System libraries
      libxcrypt
      libcap
      libgcrypt
      icu
    ];
  };
}
