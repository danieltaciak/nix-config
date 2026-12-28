{
  description = "daniel's NixOS laptop configuration (Hyprland + Serpantinum)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Serpantinum desktop shell (Qt/Quickshell based) running on Hyprland.
    # Not packaged in nixpkgs, so we vendor the upstream repo as a flake input.
    serpantinum = {
      url = "github:ilyamiro/serpantinum";
      flake = false;
    };

    # Zen Browser is not in nixpkgs; use the community flake that packages
    # the official binary.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      serpantinum,
      zen-browser,
      ...
    }:
    {
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit serpantinum zen-browser;
        };
        modules = [
          ./hosts/laptop/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.daniel = import ./home/daniel.nix;
            home-manager.extraSpecialArgs = { inherit serpantinum; };
          }
        ];
      };
    };
}
