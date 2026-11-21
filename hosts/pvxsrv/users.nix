{
  flake.modules.nixos.pvxsrv = {
    security.sudo = {
      enable = true;
      wheelNeedsPassword = false;
    };

    users.users.admin = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      # toor
      hashedPassword = "$6$wtkmlmnTodWBnkbB$Sf2/xKlSw1lLThihRDIsViHw/BHmEaRcfp6AYmCo4ffaYwh4a4sOIYPMSNu8J2s2cAuVQL3W8FawIxNbW/YSU0";
      openssh.authorizedKeys.keyFiles = [
        ../../keys/id_r4mac.pub
        ../../keys/id_rskey.pub
        ../../keys/id_termius.pub
      ];
    };
  };
}
