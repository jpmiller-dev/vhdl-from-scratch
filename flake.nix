{
  description = "A development environment in which I can learn about FPGA and VHDL";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    { self, nixpkgs, ... }:
    let
      forEachSupportedSystem = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];
    in
    {
      devShells = forEachSupportedSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages."${system}";
        in
        {
          default = pkgs.callPackage ./nix/shell.nix { };
        }
      );

      formatter = forEachSupportedSystem (system: nixpkgs.legacyPackages."${system}".nixfmt);

      checks = forEachSupportedSystem (system: {
        devShell = self.devShells."${system}".default;
      });
    };
}
