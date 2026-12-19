{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs, ... }: let
    systems = [ "x86_64-linux" ];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    packages = forAllSystems (system: let
      pkgs = import nixpkgs { inherit system; };

      cisco-packet-tracer = pkgs.callPackage ./package.nix {
        # Not committed, see README.md
        deb = self + "/CiscoPacketTracer.deb";
      };
    in {
      inherit cisco-packet-tracer;
      default = cisco-packet-tracer;
    });
  };
}
