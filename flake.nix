{
  inputs = {

    flake-parts.url = "github:hercules-ci/flake-parts";

    nixpkgs.url           =  "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url  =  "github:nixos/nixpkgs/nixos-unstable";



    # Package flakes
    claude-desktop.url = "path:./packages/claude-desktop";
    cisco-packet-tracer = {
      url = "path:./packages/cisco-packet-tracer";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { flake-parts, ... } @ inputs: flake-parts.lib.mkFlake {
    inherit inputs;
  } {
    # Supported systems (alleged)
    systems = [ "x86_64-linux" "aarch64-linux" ];


    flake = let

      # Use `fallback` if `value` is null
      orElse = value: fallback: if value != null then value else fallback;

      mkModuleTree = import ./mkModuleTree.nix;

      mkLocalPkgs = system: {
        claude-desktop       =  inputs.claude-desktop.packages.${system}.default;
        cisco-packet-tracer  =  inputs.cisco-packet-tracer.packages.${system}.default;
      };



      mkModuleTree_ = modulesDir: {
        moduleTreeName ? "modules",
        extraSpecialArgs ? {},

        # Pkgs options
        system ? null,
        overlays ? null,
        allowUnfree ? null,

      }: { config, lib, pkgs, ... } @ moduleArgs: let

        hostSystem = orElse system pkgs.stdenv.hostPlatform.system;

        mkPkgs = nixpkgs: import nixpkgs {
          system              =  hostSystem;
          overlays            =  orElse overlays    pkgs.overlays;
          config.allowUnfree  =  orElse allowUnfree pkgs.config.allowUnfree;
        };

      in mkModuleTree { inherit lib; } {
        inherit modulesDir moduleTreeName;

        configRoot = config;

        specialArgs = moduleArgs // {
          pkgs           =  mkPkgs inputs.nixpkgs;
          pkgs-unstable  =  mkPkgs inputs.nixpkgs-unstable;
          pkgs-local     =  mkLocalPkgs hostSystem;
        } // extraSpecialArgs;
      };



    in {
      lib = {
        nixosModuleTree  =  mkModuleTree_ ./modules/nixos;
        homeModuleTree   =  mkModuleTree_ ./modules/home-manager;

        # For driving `mkModuleTree` directly
        inherit mkModuleTree;
        nixosModulesDir  =  ./modules/nixos;
        homeModulesDir   =  ./modules/home-manager;
      };
    };
  };
}
