{
  imports = [ ../../../../common/os/cloudflare-ddns ];

  services.cloudflare-ddns = {
    domains = [
      "desktop.blind-guess-senior.cc"
    ];

    provider = {
      ipv4 = "local";
      ipv6 = "none";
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
