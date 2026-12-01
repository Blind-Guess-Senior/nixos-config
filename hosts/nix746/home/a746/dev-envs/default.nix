{ ... }:

{
  imports = [ ../../../../../common/dev-envs/dev-env-module-home.nix ];

  custom-env = {
    devEnvs = {
      "rust-dev" = "rust";
    };

    devEnvsKeepInStore = true;
  };
}
