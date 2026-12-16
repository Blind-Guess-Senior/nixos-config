{
  imports = [ ../../../../common/os/cloudflare-ddns ];

  services.cloudflare-ddns = {
    domains = [
      "htpc.blind-guess-senior.cc"
    ];

    provider = {
      ipv4 = "none";
      ipv6 = "local";
    };
  };

  systemd.services.cloudflare-ddns = {
    after = [
      "sops-nix.service"
      "network-online.target"
    ];
    wants = [
      "sops-nix.service"
      "network-online.target"
    ];
  };
}
