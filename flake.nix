{
  description = "qemu+nix for code evaluation";

  inputs = {
    nixpkgs.url = "nixpkgs/nixpkgs-unstable";
    nur.url = "github:nix-community/NUR";
  };

  outputs = { self, flake-utils, nixpkgs, ... }@inputs: flake-utils.lib.eachDefaultSystem (system: let
    pkgs = import nixpkgs {
      inherit system;
      config = import ./nixpkgs-config.nix;
      overlays = [
        inputs.nur.overlays.default
        (self: super: {
          path = nixpkgs; # avoids needlessly copying the nixpkgs source for the nix evaluator
          inherit (self.nur.repos.tilpner.pkgs) kernelConfig;
        })
      ];
    };
    inherit (pkgs) lib;
  in rec {
    legacyPackages = lib.callPackageWith (removeAttrs pkgs [ "qemu" ]) self {};
    packages = legacyPackages.evaluators // rec {
      inherit (legacyPackages) all;
      default = all;
    };
  });
}
