{
  config,
  inputs,
  ...
}:
let
  inherit (config.flake.modules) nixos;
in
{
  flake = {
    nixosConfigurations.pvxsrv = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        nixos.radicle-seed-node
        nixos.privex-hardware
        nixos.pvxsrv
      ];
    };

    modules.nixos.pvxsrv = {
      documentation.enable = false;

      networking = {
        hostName = "pvxsrv";
        domain = "pivozavr.store";
      };

      time.timeZone = "Europe/Stockholm";

      system.stateVersion = "25.05";
    };
  };
}
