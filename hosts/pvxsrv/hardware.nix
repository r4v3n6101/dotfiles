{
  flake.modules.nixos.privex-hardware = {
    boot = {
      loader.grub = {
        enable = true;
        efiSupport = false;
        devices = [ "/dev/sda" ];
        fsIdentifier = "label";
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

    fileSystems = {
      "/" = {
        device = "/dev/disk/by-label/nixos";
        fsType = "ext4";
      };
      "/boot" = {
        device = "/dev/disk/by-label/BOOT";
        fsType = "ext4";
      };
    };

    swapDevices = [
      {
        device = "/swapfile";
        size = 2048;
      }
    ];

    networking = {
      useNetworkd = true;
      useDHCP = false;
      usePredictableInterfaceNames = false;
    };

    services.cloud-init = {
      enable = true;
      network.enable = true;
      settings = {
        users = [ "default" ];
        disable_root = true;
        preserve_hostname = true;
        ssh_deletekeys = false;
        system_info = {
          distro = "nixos";
          network.renderers = [ "networkd" ];
          default_user = {
            name = "admin";
            groups = [ "wheel" ];
          };
        };

        resize_rootfs = true;
        growpart = {
          mode = "auto";
          devices = [ "/" ];
        };
      };
    };

    time.timeZone = "Europe/Stockholm";
  };
}
