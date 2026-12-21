{ pkgs, ... }:

{
  imports = [ ../../../../common/os/postgresql ];

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_17;
  };
}
