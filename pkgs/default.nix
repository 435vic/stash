{ pkgs, ... }:
let
  mkDenoScript = pkgs.callPackage ./mk-deno-script.nix { };
in
{
  inherit mkDenoScript;

  stash-activate = mkDenoScript {
    name = "stash-activate";
    src = ./activate/activate.ts;
    lockFile = ./activate/deno.lock;
    denoDepsHash = "sha256-ygX5sxvKlAhGuT9TPwjkin4wCsm6v0vfO2HbnlR5aBo=";
    denoArgs = [ "-A" ];
  };

  stash-cli = mkDenoScript {
    name = "stash";
    src = ./cli/cli.ts;
    lockFile = ./cli/deno.lock;
    denoDepsHash = "sha256-j9D8kIgGCbejJhavTtyiujI01Avhn9egGCkbEObSLP4=";
    denoArgs = [ "-A" ];
  };
}
