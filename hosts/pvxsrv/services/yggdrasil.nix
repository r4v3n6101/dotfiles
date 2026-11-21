{ inputs, ... }:
{
  flake.modules.nixos.pvxsrv =
    { config, ... }:
    {
      age.secrets."yggdrasil.key".file = "${inputs.secrets}/pvxsrv/yggdrasil.key.age";

      services = {
        yggdrasil = {
          enable = true;
          group = "wheel";
          openMulticastPort = false;
          settings = {
            PrivateKeyPath = config.age.secrets."yggdrasil.key".path;
            Peers = [
              "tcp://vpn.itrus.su:7991"
              "tls://cirno.nadeko.net:44442"
            ];
          };
        };

        yggdrasil-jumper = {
          enable = true;
          logLevel = "info";

          settings = {
            listen_port = 4701;
            yggdrasil_admin_reconnect = true;
            wireguard = false;
          };
        };
      };
    };
}
