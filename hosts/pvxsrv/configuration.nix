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
      nix = {
        channel.enable = false;
        optimise.automatic = true;
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 14d";
        };
        settings = {
          trusted-users = [
            "@wheel"
            "root"
          ];
          experimental-features = [
            "nix-command"
            "flakes"
          ];
        };
      };

      networking = {
        hostName = "pvxsrv";
        domain = "pivozavr.store";
      };

      security.sudo = {
        enable = true;
        wheelNeedsPassword = false;
      };

      services.openssh = {
        enable = true;
        ports = [ 20000 ];
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };

      system.stateVersion = "27.05";
    };
  };
}
