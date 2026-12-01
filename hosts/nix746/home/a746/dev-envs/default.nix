{ ... }:

{
  imports = [ ../../../../../common/dev-envs/dev-env-module-home.nix ];

  custom-env = {
    devEnvs = {
      "go-dev" = "go-pure";

      "rust-dev" = "rust";
    };

    devEnvsKeepInStore = true;
  };
}
