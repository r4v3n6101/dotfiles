{
  flake.modules.nixos.pvxsrv.services.openssh = {
    enable = true;
    openFirewall = true;
    ports = [ 20000 ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
