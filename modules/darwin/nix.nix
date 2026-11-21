{
  flake.modules.darwin.nix =
    { pkgs, ... }:
    {
      nix = {
        enable = true;
        channel.enable = false;
        package = pkgs.nixVersions.latest;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          trusted-users = [
            "@admin"
            "@wheel"
          ];
        };
      };
    };
}
