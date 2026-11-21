{ inputs, ... }:
{
  flake.modules.darwin.r4mac = {
    imports = [
      "${inputs.nix-darwin-yggdrasil}/modules/services/yggdrasil.nix"
    ];

    services = {
      openssh.enable = true;

      yggdrasil = {
        enable = true;
        settings = {
          Peers = [
            "quic://ygg-msk-1.averyan.ru:8364"
            "tls://cm1.wwire.su:2231"
            "tls://ygg-msk-1.averyan.ru:8362"
            "tls://box.paulll.cc:13338"
            "tls://yggno.de:18227"
          ];
        };
      };
    };
  };
}
