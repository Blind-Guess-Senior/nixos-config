{ lib, ... }:

{
  imports = [ ../../../../common/os/display-manager/sddm ];

  systemd.defaultUnit = lib.mkForce "multi-user.target";
}
