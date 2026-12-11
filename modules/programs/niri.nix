{ config, pkgs, user, ... }:
{
  # The pinned Home Manager revision predates its Niri module, so install the
  # compositor and manage its native KDL config directly.
  home.packages = with pkgs; [
    niri
    xwayland-satellite
    grim
    slurp
    wl-clipboard
  ];

  xdg.configFile."niri/config.kdl".source = config.lib.file.mkOutOfStoreSymlink
    "/home/${user}/flake/modules/programs/niri/config.kdl";
}
