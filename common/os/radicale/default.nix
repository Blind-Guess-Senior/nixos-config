{ lib, ... }:

{
  services.radicale = {
    enable = true;

    settings = {
      server = {
        hosts = lib.mkDefault [
          "127.0.0.1:8085"
        ];
      };
      auth = {
        type = "htpasswd";
        htpasswd_filename = "/etc/radicale/users";
        htpasswd_encryption = "bcrypt";
      };
      storage = {
        filesystem_folder = lib.mkDefault "/var/lib/radicale/collections";
      };
    };
  };
}
