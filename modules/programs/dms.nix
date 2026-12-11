{
  # Dank Material Shell is a NixOS module because it provides the greeter,
  # PAM integration, and system services in addition to the user session.
  inputs,
  pkgs,
  user,
  ...
}:
{
  imports = [ inputs.dms.nixosModules.dank-material-shell ];

  programs = {
    dms-shell = {
      enable = true;
      systemd.enable = false;
      package = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.default;

      enableSystemMonitoring = true;
      enableDynamicTheming = true;
      enableAudioWavelength = true;
      enableCalendarEvents = true;
      enableClipboardPaste = true;
    };

    dsearch = {
      enable = true;
      systemd.enable = true;
    };
  };

  services.displayManager.dms-greeter = {
    enable = true;
    compositor = {
      name = "niri";
      customConfig = ''include "/etc/dms-greeter/niri.kdl"'';
   };
  };

  # Put the greeter compositor config in /etc so it is installed on every
  # system activation and the include target cannot be missing.
  environment.etc."dms-greeter/niri.kdl".source = ./niri/greeter.kdl;

  # These options enable U2F/fingerprint authentication for selected PAM
  # services. Remove or adjust them if the machine has no compatible device.
  security.pam = {
    services.login = {
      enableGnomeKeyring = true;
      u2fAuth = true;
    };
    services.sudo.fprintAuth = true;
    services.greetd.u2fAuth = true;
    u2f = {
      enable = true;
      control = "sufficient";
      settings = {
        cue = true;
        interactive = true;
      };
    };
  };

  # Pick Niri as the greeter's initial session. Hyprland remains available in
  # the session selector because it is enabled system-wide.
  services.displayManager.defaultSession = "niri";

  environment.systemPackages = [
    inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  home-manager.users.${user}.systemd.user.services.dms-inhibit = {
    Unit = {
      Description = "Hold sleep inhibitor while quickshell DMS runs";
    };
    Service = {
      ExecStart = ''
        /run/current-system/sw/bin/systemd-inhibit --what=sleep --why="DMS active" --mode=block \
        /bin/sh -c "while /run/current-system/sw/bin/pgrep -u ${user} quickshell >/dev/null; do sleep 5; done"
      '';
      Restart = "no";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
