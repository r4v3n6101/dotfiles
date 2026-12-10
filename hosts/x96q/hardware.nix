{
  inputs,
  self,
  ...
}:
{
  flake.modules.nixos.x96q =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) linux-armbian-sunxi64 uboot-x96q;
      boardDTB = "sun50i-h313-x96q-lpddr3.dtb";
    in
    {
      imports = [
        "${inputs.nixpkgs}/nixos/modules/installer/sd-card/sd-image.nix"
      ];

      image.baseName = "nixos-x96q";
      sdImage = {
        compressImage = false;
        rootVolumeLabel = "NIXOS_X96Q";

        populateFirmwareCommands = "";

        populateRootCommands = ''
          ${config.boot.loader.generic-extlinux-compatible.populateCmd} \
            -c ${config.system.build.toplevel} -d ./files/boot
        '';

        postBuildCommands = ''
          dd if=${uboot-x96q} of="$img" bs=1024 seek=8 conv=notrunc status=none
        '';
      };

      boot = {
        kernelPackages = pkgs.linuxPackagesFor linux-armbian-sunxi64;
        kernelPatches = [
          {
            name = "h616-cpu-pll-notifier";
            patch = pkgs.fetchpatch {
              name = "h616-cpu-pll-notifier.patch";
              url = "https://git.kernel.org/pub/scm/linux/kernel/git/sunxi/linux.git/patch/?id=0ec5e7572ddcb2b3c111cea8850585f1ec82b3db";
              hash = "sha256-8onHVQx865RKPTgKB6puSQ12q39cvJgndsghs5WeqJY=";
            };
          }
        ];
        kernelModules = [ "g_serial" ];

        kernelParams = [
          "earlycon"
          "console=ttyS0,115200n8"
          "rootwait"
        ];

        initrd = {
          includeDefaultModules = false;
          # Register the GPU power domain before udev loads Panfrost.
          kernelModules = [ "sun50i_h6_prcm_ppu" ];
          systemd.tpm2.enable = false;
        };

        loader = {
          grub.enable = false;
          generic-extlinux-compatible.enable = true;
        };
      };

      systemd.targets.getty.wants = [ "serial-getty@ttyGS0.service" ];

      hardware = {
        enableAllHardware = lib.mkForce false;

        deviceTree = {
          enable = true;
          name = "allwinner/${boardDTB}";
          filter = boardDTB;
          overlays = [
            {
              name = "x96q";
              dtsText = ''
                /dts-v1/;
                /plugin/;
                / { compatible = "hechuang,x96-q"; };
                &usbotg { status = "okay"; dr_mode = "peripheral"; };
                &ehci0 { status = "disabled"; };
                &ohci0 { status = "disabled"; };
                &mmc1 { status = "disabled"; };
              '';
            }
          ];
        };
      };

      fileSystems."/" = {
        device = "/dev/disk/by-label/NIXOS_X96Q";
        fsType = "ext4";
        options = [ "noatime" ];
      };
    };
}
