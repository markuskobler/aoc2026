{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems = f: builtins.mapAttrs f nixpkgs.legacyPackages;
    in
    {
      devShells = forAllSystems (
        _: pkgs: {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.curl
              pkgs.just
              pkgs.zig_0_17
              pkgs.zls
            ];
          };
        }
      );
    };
}
