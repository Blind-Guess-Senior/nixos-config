{ ... }:

{
  imports = [ ../../../../../common/dev-envs/dev-env-module-home.nix ];

  custom-env = {
    devEnvs = {
      "oi-dev" = "cpp-oi";

      "go-dev" = "go-pure";

      "godot-dev" = "godot-cpp";

      "rust-dev" = "rust";
    };

    devEnvsKeepInStore = true;
  };
}
