{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.custom.antigravity;

  agyPkg =
    if cfg.proxyUrl == null then
      pkgs.antigravity-cli
    else
      pkgs.writeShellApplication {
        name = "agy";
        runtimeEnv = {
          HTTP_PROXY = cfg.proxyUrl;
          HTTPS_PROXY = cfg.proxyUrl;
          http_proxy = cfg.proxyUrl;
          https_proxy = cfg.proxyUrl;
        };

        text = ''
          exec ${lib.getExe pkgs.antigravity-cli} "$@"
        '';
      };
in
{
  options.custom.antigravity = {
    proxyUrl = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "http://127.0.0.1:7897";
      description = "Proxy URL for agy CLI. Set to null to disable proxy.";
    };
  };

  config = {
    home.packages = [ agyPkg ];
  };
}
