{ ... }:

{
  imports = [ ../../../../common/os/openssh ];

  services.openssh = {
    ports = [
      2222
    ];
  };
}
