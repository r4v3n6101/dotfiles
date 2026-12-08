{
  config,
  inputs,
  ...
}:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.darwin.r4mac =
    { config, ... }:
    {
      imports = [
        inputs.home-manager.darwinModules.home-manager
      ];

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = {
          inherit inputs;
        };
        backupFileExtension = "build";
        users.${config.system.primaryUser}.imports = [
          homeManager.tools
          homeManager.kitty
          homeManager.nixvim
        ];
      };
    };
}
