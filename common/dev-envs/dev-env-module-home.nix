{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.custom-env.devEnvs;
  keepInStore = config.custom-env.devEnvsKeepInStore;

  system = pkgs.stdenv.hostPlatform.system;
  devShells = inputs.self.devShells.${system} or { };
in
{
  options.custom-env = {
    devEnvs = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Dev envs that enabled for current device.";
    };

    devEnvsKeepInStore = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Toggle whether keep devShell dependencies in /nix/store to avoid GC.";
    };
  };

  config = lib.mkIf (cfg != { }) {
    home.packages = lib.mapAttrsToList (
      cmdName: shellName:
      pkgs.writeShellScriptBin cmdName ''
        ${lib.optionalString keepInStore "# ${devShells.${shellName}.inputDerivation}\n"}
        if [ $# -eq 0 ]; then
          exec nix develop "path:${inputs.self.outPath}#${shellName}" -c "''${SHELL:-bash}"
        else
          exec nix develop "path:${inputs.self.outPath}#${shellName}" "$@"
        fi
      ''
    ) cfg;
  };
}
