{
  pkgs,
  user ? pkgs.system,
  ...
}:
{
  # These are command-line tools for working with containers. The services
  # themselves are configured in the virtualisation block below.
  environment.systemPackages = with pkgs; [
    #    freerdp
    # virt-manager
    # virt-viewer
    distrobox
    docker-compose
    docker-buildx
    dockfmt # Dockerfile formatter
    docker-ls # Language server
    lazydocker # Docker UI
  ];
  virtualisation = {
    # libvirtd = {
    #   enable = true;
    #   qemu = {
    #     package = pkgs.qemu_kvm;
    #     runAsRoot = true;
    #   };
    # };
    # Docker is rootless for normal user commands and also enabled as a
    # system service for compatibility with tools that expect its socket.
    docker = {
      enable = true;
      rootless = {
        package = pkgs.docker;
        setSocketVariable = true;
        enable = true;
      };
      enableOnBoot = true;
      autoPrune.enable = true;
      extraPackages = with pkgs; [ criu ];
      daemon.settings = {
        log-driver = "json-file";
        log-opts = {
          "max-size" = "100m";
          "max-file" = "3";
        };
      };
    };
    # lxc = {
    #   enable = true;
    #   unprivilegedContainers = true;
    #   defaultConfig = ''
    #     lxc.net.0.type = veth
    #     lxc.net.0.link = lxcbr0
    #     lxc.net.0.flags = up
    #     lxc.idmap = u 0 100000 65536
    #     lxc.idmap = g 0 100000 65536
    #   '';
    #   usernetConfig = "${user} veth lxcbr0 10";
    # };
    spiceUSBRedirection.enable = true;
  };
  # environment.variables = { VAGRANT_DEFAULT_PROVIDER = "libvirt"; };
  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = true;
    "net.ipv4.conf.default.forwarding" = true;
  };
}
