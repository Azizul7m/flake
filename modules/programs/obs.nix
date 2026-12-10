{pkgs, ...}:
# let 
# fly-scoreboard = {};
# in
{
  programs = { 
    obs-studio = {
      enable = true;
      enableVirtualCamera = true;
      plugins = with pkgs.obs-studio-plugins; [
        input-overlay
        wlrobs
        waveform
        droidcam-obs
        obs-backgroundremoval
        obs-composite-blur
        obs-teleport
        obs-text-pthread
        obs-transition-table
      ]
      # ++
      # [
      #   fly-scoreboard
      # ]
      ;
    };
  };
}
