{ pkgs ? import <nixpkgs> { }
, lib ? let
    inherit pkgs;
  in
  pkgs.lib
}:
let
  nixUtilities = with pkgs; [
    nixd
    nixfmt
  ];
  devUtilities = with pkgs; [
    (yosys.withPlugins [
      pkgs.yosys-ghdl
    ])
    ghdl
    vhdl-ls
    nextpnr
    python3Packages.apycula
    gtkwave
    openfpgaloader
    tio
  ];
in
pkgs.mkShell {
  packages = lib.flatten nixUtilities ++ devUtilities;
}
