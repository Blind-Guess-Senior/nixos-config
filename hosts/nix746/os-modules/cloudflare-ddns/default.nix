{
  imports = [ ../../../../common/os/cloudflare-ddns ];

  services.cloudflare-ddns = {
    domains = [
      "laptop.blind-guess-senior.cc"
    ];

    provider = {
      ipv4 = "local";
      ipv6 = "local";
    };
  };
}
