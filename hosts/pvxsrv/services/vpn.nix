{ inputs, ... }:
{
  flake.modules.nixos.pvxsrv =
    { config, pkgs, ... }:
    {
      imports = [
        ../../../yank/telemt.nix
      ];

      age.secrets = {
        "sing-box.json".file = "${inputs.secrets}/pvxsrv/sing-box.json.age";
        "telemt.conf".file = "${inputs.secrets}/pvxsrv/telemt.conf.age";
        "wg.key" = {
          file = "${inputs.secrets}/pvxsrv/wg.key.age";
          owner = "root";
          mode = "0400";
        };
      };

      users.users.sing-box.extraGroups = [ "caddy" ];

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

      services = {
        caddy = {
          enable = true;
          openFirewall = false;
          httpsPort = 4432;
          virtualHosts."${config.networking.domain}".extraConfig = ''
            reverse_proxy https://itunes.apple.com {
              header_up Host {upstream_hostport}
            }
          '';
        };

        sing-box = {
          enable = true;
          settings = {
            _secret = config.age.secrets."sing-box.json".path;
            quote = false;
          };
        };

        telemt = {
          enable = true;
          configFile = config.age.secrets."telemt.conf".path;
        };
      };

      systemd = {
        paths.restart-sing-box-on-caddy-cert-change = {
          wantedBy = [ "multi-user.target" ];
          pathConfig = {
            PathChanged = [
              "/var/lib/caddy/.local/share/caddy/certificates/acme-v02.api.letsencrypt.org-directory/${config.networking.domain}/${config.networking.domain}.crt"
              "/var/lib/caddy/.local/share/caddy/certificates/acme-v02.api.letsencrypt.org-directory/${config.networking.domain}/${config.networking.domain}.key"
            ];
            Unit = "restart-sing-box-on-caddy-cert-change.service";
          };
        };

        services.restart-sing-box-on-caddy-cert-change = {
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.systemd}/bin/systemctl restart sing-box.service";
          };
        };
      };
    };
}
