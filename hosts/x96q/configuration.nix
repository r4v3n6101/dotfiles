{
  config,
  inputs,
  ...
}:
let
  inherit (config.flake.modules) nixos;
  user = "r4v3n6101";
in
{
  flake = {
    nixosConfigurations.x96q = inputs.nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";

      modules = [
        nixos.x96q
      ];
    };

    modules.nixos.x96q = {
      nix.settings = {
        trusted-users = [
          "@wheel"
          "root"
        ];

        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };

      security.sudo = {
        enable = true;
        wheelNeedsPassword = false;
      };

      users.users.${user} = {
        isNormalUser = true;
        initialPassword = "toor";
        openssh.authorizedKeys.keyFiles = [
          "${inputs.self}/keys/id_r4mac.pub"
          "${inputs.self}/keys/id_rskey.pub"
          "${inputs.self}/keys/id_termius.pub"
        ];
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };

      networking = {
        hostName = "x96q";
        networkmanager.enable = true;
        nftables.enable = true;
      };

      services.openssh = {
        enable = true;

        settings = {
          PasswordAuthentication = false;
          PermitRootLogin = "no";
        };
      };

      time.timeZone = "Europe/Moscow";
      i18n.defaultLocale = "en_US.UTF-8";

      system.stateVersion = "26.11";
    };
  };
}
