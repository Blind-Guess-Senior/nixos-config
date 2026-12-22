{ ... }:

{
  imports = [ ../../../../common/os/clamav ];

  services.clamav = {
    daemon = {
      enable = false;
    };
    updater = {
      enable = true;
      interval = "*-*-* 04:00:00";
    };
    scanner = {
      enable = false;
    };
  };
}
