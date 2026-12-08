{
  flake.modules.darwin.r4mac =
    { pkgs, ... }:
    {
      environment = with pkgs; {
        shells = [ fish ];
        systemPackages = [
          (lib.hiPrio pkgs.uutils-coreutils-noprefix)

          # Only client
          openssh
        ];
      };

      programs.fish.enable = true;
    };
}
