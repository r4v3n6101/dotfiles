{
  config,
  inputs,
  ...
}:
let
  inherit (config.flake.modules) darwin;
in
{
  flake = {
    darwinConfigurations.r4mac = inputs.nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      modules = [
        darwin.nix
        darwin.linux-builder
        darwin.r4mac
        darwin.customization
      ];
    };

    modules.darwin.r4mac =
      { pkgs, ... }:
      let
        user = "r4v3n6101";
      in
      {
        system = {
          stateVersion = 6;
          primaryUser = user;
        };

        users.users.${user} = {
          home = "/Users/${user}";
          shell = pkgs.fish;
          openssh.authorizedKeys.keyFiles = [
            "${inputs.self}/keys/id_termius.pub"
          ];
        };

        networking = {
          computerName = "🫨💼";
          hostName = "r4mac";
          wakeOnLan.enable = true;
        };

        security.pam.services.sudo_local.touchIdAuth = true;
      };
  };
}
