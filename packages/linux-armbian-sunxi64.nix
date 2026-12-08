{
  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    let
      version = "6.18.67";
      localVersion = "-current-sunxi64";
      armbian = builtins.fetchTree {
        type = "github";
        owner = "armbian";
        repo = "build";
        rev = "41ca6b3486aed8f8bb78b5e738e376eb46cf623a";
        narHash = "sha256-pQIbN+HJcBclEo2faO0FmBew8yMYxxWCXWCONfZ+X+c=";
      };
      patchDir = "${armbian}/patch/kernel/archive/sunxi-${lib.versions.majorMinor version}";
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
    lib.optionalAttrs (system == "aarch64-linux") {
      packages.linux-armbian-sunxi64 =
        (pkgs.buildLinux {
          pname = "linux-armbian-sunxi64";
          inherit version;
          modDirVersion = version + localVersion;
          src = pkgs.fetchurl {
            url = "mirror://kernel/linux/kernel/v6.x/linux-${version}.tar.xz";
            hash = "sha256-UQGuy5GYyBU/aRW19RhjM7jl8Bt/Ga5GXznBTcOgpUw=";
          };
          # Expand Armbian's defconfig with the defaults from the patched kernel.
          defconfig = "alldefconfig";
          enableCommonConfig = false;
          autoModules = false;
          extraMakeFlags = [
            "KCONFIG_ALLCONFIG=${armbian}/config/kernel/linux-sunxi64-current.config"
            "LOCALVERSION=${localVersion}"
          ];
          kernelPatches = armbianPatches ++ [
            {
              name = "h616-cpu-pll-notifier";
              patch = pkgs.fetchpatch {
                name = "h616-cpu-pll-notifier.patch";
                url = "https://git.kernel.org/pub/scm/linux/kernel/git/sunxi/linux.git/patch/?id=0ec5e7572ddcb2b3c111cea8850585f1ec82b3db";
                hash = "sha256-8onHVQx865RKPTgKB6puSQ12q39cvJgndsghs5WeqJY=";
              };
            }
          ];
        }).overrideAttrs
          (previous: {
            nativeBuildInputs = previous.nativeBuildInputs ++ [ pkgs.ubootTools ];
            postPatch = previous.postPatch + ''
              # Armbian ships extra board trees and overlays outside series.conf.
              dtsDir=arch/arm64/boot/dts/allwinner
              cp ${patchDir}/dt_64/* "$dtsDir/"
              mkdir -p "$dtsDir/overlay"
              cp ${patchDir}/overlay_64/* "$dtsDir/overlay/"
              (
                cd "$dtsDir"
                for dts in *.dts; do
                  dtb="''${dts%.dts}.dtb"
                  grep -Fqw "$dtb" Makefile || printf 'dtb-$(CONFIG_ARCH_SUNXI) += %s\n' "$dtb" >> Makefile
                done
                echo 'subdir-y += overlay' >> Makefile
              )
            '';
            postInstall =
              lib.optionalString previous.passthru.buildDTBs ''
                # Armbian's dtbs_install looks for these in the source tree when building with O=.
                install -m644 "$buildRoot"/arch/arm64/boot/dts/allwinner/overlay/*.scr "$out/dtbs/allwinner/overlay/"
              ''
              + previous.postInstall;
          });
    };
}
