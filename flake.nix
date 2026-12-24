{
  description = "Blind Guess Senior's Nix configuration";

  inputs = {
    # ======= core inputs ======= #
    # This is pointing to an unstable release.
    # If you prefer a stable release instead, you can this to the latest number shown here: https://nixos.org/download
    # i.e. nixos-24.11
    # Use `nix flake update` to update the flake to the latest revision of the chosen release channel.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ======= dev inputs ======= #
    nix-jetbrains-plugins.url = "git+https://github.com/nix-community/nix-jetbrains-plugins";
    nix-vscode-extensions.url = "git+https://github.com/nix-community/nix-vscode-extensions";

    # ======= extra lib inputs ======= #
    dwproton.url = "github:imaviso/dwproton-flake";

    # ======= extra package inputs ======= #
    # deepseek-harness.url = "github:moraxyc/deepseek-harness.nix";
    claude-code-packed.url = "github:sadjow/claude-code-nix";
    cc-switch-community-v4package = {
      url = "github:dahai9/cc-switch-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blind-guess-senior-nix-packages = {
      url = "github:Blind-Guess-Senior/nix-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ======= extra service inputs ======= #
    # nix-minecraft.url = "github:Infinidoge/nix-minecraft";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      sops-nix,
      nix-vscode-extensions,
      blind-guess-senior-nix-packages,
      ...
    }:
    let
      inherit (self) outputs;
      settings = import ./settings.nix;
      hostinfoes = import ./hostinfo.nix;

      arguments = { inherit inputs outputs settings; };

      homeArguments = arguments // {
        utils = import ./utils;
      };

      argumentsWithHostinfo =
        host:
        arguments
        // {
          hostinfo = hostinfoes.${host};
        };

      devOverlays = [
        nix-vscode-extensions.overlays.default
      ];

      envSystems = [
        "x86_64-linux"
      ];

      forallEnvSystems = nixpkgs.lib.genAttrs envSystems;
    in
    {
      devShells = forallEnvSystems (
        system:
        import ./common/dev-envs/default.nix {
          pkgs = import nixpkgs {
            inherit system;
            overlays = devOverlays;
            config = {
              allowUnfree = true;
            };
          };
        }
      );

      nixosConfigurations = {
        "${settings.htpcHostName}" = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = argumentsWithHostinfo settings.htpcHostName;

          modules = [
            ./hosts/${settings.htpcHostName}/configuration.nix
            ./hosts/${settings.htpcHostName}/os-modules/main.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = homeArguments;
              home-manager.backupFileExtension = "hm-backup";
              home-manager.overwriteBackup = true;

              home-manager.sharedModules = [
                sops-nix.homeModules.default
              ];

              home-manager.users = {
                a746 = {
                  imports = [
                    ./hosts/${settings.htpcHostName}/home/a746/home.nix
                  ];
                };

                Pale = {
                  imports = [
                    ./hosts/${settings.htpcHostName}/home/Pale/home.nix
                  ];
                };
              };
            }

            sops-nix.nixosModules.sops
          ];
        };

        "${settings.laptopHostName}" = nixpkgs.lib.nixosSystem {
          specialArgs = argumentsWithHostinfo settings.laptopHostName;

          modules = [
            ./hosts/${settings.laptopHostName}/configuration.nix
            ./hosts/${settings.laptopHostName}/os-modules/main.nix

            {
              nixpkgs.overlays = [
                nix-vscode-extensions.overlays.default

                # inputs.deepseek-harness.overlays.default

                blind-guess-senior-nix-packages.overlays.full
              ];
            }

            blind-guess-senior-nix-packages.nixosModuleSets.full

            sops-nix.nixosModules.sops

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = homeArguments;
              home-manager.backupFileExtension = "hm-backup";
              home-manager.overwriteBackup = true;

              home-manager.sharedModules = [
                sops-nix.homeModules.default
                blind-guess-senior-nix-packages.homeModuleSets.full
              ];

              home-manager.users = {
                a746 = {
                  imports = [
                    ./hosts/${settings.laptopHostName}/home/a746/home.nix
                  ];
                };
              };
            }
          ];
        };

        "${settings.desktopHostName}" = nixpkgs.lib.nixosSystem {
          specialArgs = argumentsWithHostinfo settings.desktopHostName;

          modules = [
            ./hosts/${settings.desktopHostName}/configuration.nix
            ./hosts/${settings.desktopHostName}/os-modules/main.nix

            {
              nixpkgs.overlays = [
                nix-vscode-extensions.overlays.default
              ];
            }

            sops-nix.nixosModules.sops

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = homeArguments;
              home-manager.backupFileExtension = "hm-backup";
              home-manager.overwriteBackup = true;

              home-manager.sharedModules = [
                sops-nix.homeModules.default
              ];

              home-manager.users = {
                a746 = {
                  imports = [
                    ./hosts/${settings.desktopHostName}/home/a746/home.nix
                  ];
                };
              };
            }
          ];
        };

        "${settings.lotfunHostName}" = nixpkgs.lib.nixosSystem {
          specialArgs = argumentsWithHostinfo settings.lotfunHostName;

          modules = [
            ./hosts/${settings.lotfunHostName}/configuration.nix
            ./hosts/${settings.lotfunHostName}/os-modules/main.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = homeArguments;
              home-manager.backupFileExtension = "hm-backup";
              home-manager.overwriteBackup = true;

              home-manager.sharedModules = [
                sops-nix.homeModules.default
              ];

              home-manager.users = {
                a746 = {
                  imports = [
                    ./hosts/${settings.lotfunHostName}/home/a746/home.nix
                  ];
                };
              };
            }

            sops-nix.nixosModules.sops
          ];
        };
      };
    };
}
