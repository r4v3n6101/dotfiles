{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages = {
        uboot-x96q =
          pkgs.runCommand "u-boot-x96q-2026.10"
            {
              src = pkgs.fetchurl {
                url = "https://github.com/warpme/miniarch/releases/download/7cf81fc7b6/MiniArch-15.4.1-05.08.2026-7.3.8-board-h313.x96_q_lpddr3-SD-Image.img.xz";
                hash = "sha256-oVD+VTNKICICo4Dvssv8xlGmX3mDJ79MehJj+0iaUCk=";
              };
              nativeBuildInputs = [ pkgs.xz ];
            }
            ''
              dd of="$out" bs=64K skip=8192 count=935593 iflag=skip_bytes,count_bytes,fullblock \
                status=none < <(xz -dc "$src")
              echo "d1d9813fa5c839a892e51cd352b0c3a8e27723324cd224d71de41f15098f3857  $out" | sha256sum -c
            '';

        linux-armbian-sunxi64 =
          let
            linux = pkgs.linux_6_18;
            board = "sun50i-h313-x96q-lpddr3";
            localVersion = "-current-sunxi64";
            armbian = fetchTree {
              type = "github";
              owner = "armbian";
              repo = "build";
              rev = "a4b80d129cd308fc85a0e95e7e5e24e1e399ef13";
              narHash = "sha256-HJ1X3JQ+xj/qohmwDeEMf0UE96CqQ5GPBat5H7iDT9Y=";
            };
            patchDir = "${armbian}/patch/kernel/archive/sunxi-${lib.versions.majorMinor linux.version}";
            # Armbian applies loose patches in filename order after series.conf.
            loosePatches = lib.filter (lib.hasSuffix ".patch") (builtins.attrNames (builtins.readDir patchDir));
            armbianPatches = lib.pipe (builtins.readFile "${patchDir}/series.conf") [
              (lib.splitString "\n")
              (map (line: lib.trim (lib.head (lib.splitString "#" line))))
              (lib.filter (line: line != "" && !(lib.hasPrefix "-" line)))
              (series: series ++ loosePatches)
              (map (name: {
                inherit name;
                patch = "${patchDir}/${name}";
              }))
            ];
          in
          (linux.override {
            pname = "linux-armbian-sunxi64";
            argsOverride.modDirVersion = linux.version + localVersion;
            # Expand Armbian's defconfig with the defaults from the patched kernel.
            defconfig = "alldefconfig";
            enableCommonConfig = false;
            autoModules = false;
            extraMakeFlags = [
              "KCONFIG_ALLCONFIG=${armbian}/config/kernel/linux-sunxi64-current.config"
              "LOCALVERSION=${localVersion}"
            ];
            kernelPatches = armbianPatches;
          }).overrideAttrs
            (previous: {
              postPatch = previous.postPatch + ''
                dts=arch/arm64/boot/dts
                cp ${patchDir}/dt_64/${board}.dts "$dts/allwinner/"
                echo 'dtb-y := allwinner/${board}.dtb' > "$dts/Makefile"
              '';
            });
      };
    };
}
