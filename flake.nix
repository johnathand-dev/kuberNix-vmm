{
  description = "A basic flake with a shell";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    proxmox-nixos.url = "github:SaumonNet/proxmox-nixos";
  };

  outputs = { self, nixpkgs, proxmox-nixos, nixos-generators ,... }:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    packages.${system}.default = {
      amazon = nixos-generators.nixosGenerate {
      inherit system;
      modules = [
        ./configuration.nix
        proxmox-nixos.nixosModules.proxmox-ve
        ({ pkgs, lib, ... }: {
          services.proxmox-ve = {
            enable = true;
            ipAddress = "192.168.0.1";
          };

          pkgs.overlays = [
            proxmox-nixos.overlays.${system}
          ];

          # The rest of your configuration...
        })
      ];
      format = "amazon";
        
      };
    };
  };
}