{
  description = "daniel's NixOS laptop configuration (Hyprland + Serpantinum)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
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
      zen-browser,
      ...
    }:
    {
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit zen-browser; };
        modules = [
          ./hosts/laptop/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # specialArgs above only reaches NixOS modules; forward zen-browser
            # so home/daniel.nix can reference the browser by store path.
            home-manager.extraSpecialArgs = { inherit zen-browser; };
            home-manager.users.daniel = import ./home/daniel.nix;
          }
        ];
      };
    };
}
