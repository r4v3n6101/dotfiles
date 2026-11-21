{ inputs, ... }:
{
  flake.modules.nixos.privex-hardware = {
    imports = [
      inputs.disko.nixosModules.disko
    ];

    boot = {
      loader.grub = {
        enable = true;
        efiSupport = false;
      };
      initrd.availableKernelModules = [
        "virtio"
        "virtio_pci"
        "virtio_blk"
        "virtio_scsi"
      ];

      kernelParams = [ "console=ttyS0" ];
      kernel.sysctl = {
        "net.ipv4.ip_forward" = 1;
        "net.ipv6.conf.all.forwarding" = 1;
        "net.core.default_qdisc" = "fq";
        "net.ipv4.tcp_congestion_control" = "bbr";
      };
    };

    disko.devices.disk.main = {
      type = "disk";
      device = "/dev/sda";

      content = {
        type = "gpt";

        partitions = {
          bios = {
            size = "1M";
            type = "EF02";
          };

          boot = {
            size = "1G";

            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/boot";
            };
          };

          swap = {
            size = "2G";

            content = {
              type = "swap";
            };
          };

          root = {
            size = "100%";

            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };

    services.cloud-init = {
      enable = true;
      network.enable = true;
      ext4.enable = true;
    };
  };
}
