{
  description = "NixOS Hyprland";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixgl = {
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    herdr-nix = {
      url = "github:herdrdev/herdr-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-dokploy = {
      url = "github:el-kurto/nix-dokploy/2eb074e2f713dbfaa299ee50975e1688eaed0ecf"; # Dokploy v0.31.13. Back up its database before changing this
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hermes-agent.url = "github:NousResearch/hermes-agent"; # Keeps its own nixpkgs, which its build is tested with
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, nixgl, herdr-nix, nix-dokploy, hermes-agent, ... }:
    let
      host = import ./host/host.nix;

      pkgsUnstable = system: import nixpkgs-unstable {
        system = system;
        config.allowUnfree = true;
      };

      mkHomeConfiguration = host:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = host.arch;
            config.allowUnfree = true;
          };
          extraSpecialArgs = {
            inherit host nixgl herdr-nix;
            pkgsUnstable = pkgsUnstable host.arch;
          };
          modules = [
            ./host/home.nix
          ];
        };

      mkNixOSConfiguration = host:
        nixpkgs.lib.nixosSystem {
          system = host.arch;
          specialArgs = {
            inherit host nix-dokploy hermes-agent;
            pkgsUnstable = pkgsUnstable host.arch;
          };
          modules = [
            ./host/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = {
                  inherit host herdr-nix;
                  pkgsUnstable = pkgsUnstable host.arch;
                };
                users."${host.user}" = import ./host/home.nix;
                backupFileExtension = "backup";
              };
            }
          ];
        };
    in if host.type == "home" then {
      homeConfigurations."${host.hostname}" = mkHomeConfiguration host;
    } else {
      nixosConfigurations."${host.hostname}" = mkNixOSConfiguration host;
    };
}
