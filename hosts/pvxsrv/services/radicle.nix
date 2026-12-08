{ inputs, ... }:
{
  flake.modules.nixos.pvxsrv =
    { config, ... }:
    {
      nixpkgs = {
        config.permittedInsecurePackages = [
          "radicle-node-1.10.3"
        ];
        overlays = [
          (final: prev: {
            radicle-node = prev.radicle-node.overrideAttrs (old: {
              nativeCheckInputs = old.nativeCheckInputs ++ [
                final.jq
                final.jujutsu
              ];

              postPatch = (old.postPatch or "") + ''
                patchShebangs --build crates/radicle-cli/examples/rad-cob-multiset
              '';
            });
          })
        ];
      };

      age.secrets."radicle.key".file = "${inputs.secrets}/pvxsrv/radicle.key.age";

      networking.firewall.allowedTCPPorts = [
        80
        443
      ];

      services = {
        caddy = {
          enable = true;
          openFirewall = false;
          httpsPort = 443;
        };

        radicle = {
          privateKey = config.age.secrets."radicle.key".path;
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGMI6h1iQfRsUnB9fc2ciY+d0adLer9LRNAsWAkg28lV radicle";
        };
      };
    };
}
