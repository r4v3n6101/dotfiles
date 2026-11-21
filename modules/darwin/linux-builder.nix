{ inputs, ... }:
{
  flake.modules.darwin.linux-builder =
    { pkgs, ... }:
    {
      nixpkgs.overlays = [
        inputs.vzvm.overlays.default
      ];

      nix.linux-builder = {
        enable = true;
        ephemeral = true;
        systems = [
          "aarch64-linux"
          "x86_64-linux"
        ];

        package = pkgs.darwin.linux-builder-vz;
        config = {
          nix.settings.build-dir = "/nix/.rw-store/build";
          virtualisation = {
            cores = 6;
            darwin-builder = {
              memorySize = 8 * 1024;
              diskSize = 100 * 1024;
            };
          };
        };
      };
    };
}
