{
  description = "Advent of Code 2026";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          swi-prolog
          uiua
          pypy3
          (python3.withPackages (
            pkgs: with pkgs; [
              pandas
              numpy
              networkx
              z3-solver
              shapely
            ]
          ))
          (haskellPackages.ghcWithPackages (
            pkgs: with pkgs; [
              linear
              search-algorithms
              split
            ]
          ))
        ];
      };
    };
}
