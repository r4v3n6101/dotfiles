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
        inputs.mac-app-util.darwinModules.default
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
          inputs.mac-app-util.homeManagerModules.default
          homeManager.tools
          homeManager.kitty
          homeManager.nixvim
        ];
      };
    };
}
