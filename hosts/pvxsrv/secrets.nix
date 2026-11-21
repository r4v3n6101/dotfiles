{ inputs, ... }:
{
  flake.modules.nixos.pvxsrv = {
    imports = [
      inputs.agenix.nixosModules.default
      inputs.agenix-rekey.nixosModules.default
    ];

    age.rekey = rec {
      storageMode = "derivation";
      agePlugins = [
        inputs.age-plugin-gpg.packages.aarch64-darwin.default
        inputs.age-plugin-gpg.packages.aarch64-linux.default
        inputs.age-plugin-gpg.packages.x86_64-linux.default
      ];

      masterIdentities = [ ];
      hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIElQRo7iSxrQ/rnEuLQh/srSVzhcS6ziZGcschAjlATC";
      extraEncryptionPubkeys = [
        "age1gpg129dtszlf0fkewgzxd9d6qe680rvu5ttl9cdads"
        hostPubkey
      ];
    };
  };
}
