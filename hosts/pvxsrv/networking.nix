{ inputs, ... }:
{
  flake.modules.nixos.pvxsrv =
    { config, ... }:
    {
      age.secrets."wg.key" = {
        file = "${inputs.secrets}/pvxsrv/wg.key.age";
        owner = "root";
        mode = "0400";
      };

      networking = {
        firewall = {
          interfaces.tun0.allowedUDPPorts = [ 51820 ];
          allowedTCPPorts = [
            80
            443
          ];
          allowedUDPPorts = [
            443
          ];
        };

        nat = {
          enable = true;
          externalInterface = "eth0";
          internalInterfaces = [ "wg0" ];
        };

        wireguard.interfaces.wg0 = {
          ips = [ "10.0.0.1/32" ];
          listenPort = 51820;
          mtu = 1200;

          privateKeyFile = config.age.secrets."wg.key".path;
          peers = [
            {
              publicKey = "9a4HgmdPX8supsgLSxJbOahaczIBynXJ76mHqMj5VlQ=";
              allowedIPs = [ "10.0.0.2/32" ];
            }
          ];
        };
      };
    };
}
