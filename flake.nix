{
  description = "Nix configuration for my machines";

  inputs = {
    # nixos-unstable = nixpkgs-unstable + nixos testing
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-nvim = {
      url = "github:jollyroger182/nix.nvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    taut = {
      url = "github:jeremy46231/taut";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # private repo with per-host modules that shouldn't be public
    private.url = "git+ssh://git@github.com/jollyroger182/nix-private";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      nix-nvim,
      taut,
      sops-nix,
      disko,
      private,
      ...
    }:
    let
      specialArgs = hostName: flakeAttr: {
        inherit
          self
          hostName
          flakeAttr
          nix-nvim
          sops-nix
          ;
      };
      modules = [
        {
          nixpkgs.overlays = [
            nix-nvim.overlays.default
            taut.overlays.default
          ];
        }
      ];
    in
    {
      # sudo nixos-rebuild switch --flake .#mira
      nixosConfigurations.mira = nixpkgs.lib.nixosSystem {
        specialArgs = specialArgs "mira" "nixosConfigurations";
        modules = [
          ./hosts/mira
          home-manager.nixosModules.home-manager
        ]
        ++ modules;
      };

      # sudo nixos-rebuild switch --flake .#orac
      nixosConfigurations.orac = nixpkgs.lib.nixosSystem {
        specialArgs = specialArgs "orac" "nixosConfigurations";
        modules = [
          ./hosts/orac
          private.nixosModules.orac
          home-manager.nixosModules.home-manager
        ]
        ++ modules;
      };

      # sudo nixos-rebuild switch --flake .#lax
      # first install: nix run github:nix-community/nixos-anywhere -- --flake .#lax --build-on remote root@<ip>
      nixosConfigurations.lax = nixpkgs.lib.nixosSystem {
        specialArgs = specialArgs "lax" "nixosConfigurations";
        modules = [
          ./hosts/lax
          private.nixosModules.lax
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
        ]
        ++ modules;
      };

      # sudo darwin-rebuild switch --flake .#Nico
      darwinConfigurations.Nico = nix-darwin.lib.darwinSystem {
        specialArgs = specialArgs "Nico" "darwinConfigurations";
        modules = [
          ./hosts/nico
          home-manager.darwinModules.home-manager
        ]
        ++ modules;
      };
    };
}
