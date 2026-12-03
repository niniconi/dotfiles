{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # archive/compression
    p7zip
    zip
    unzip
    # system info/monitoring
    file
    btop
    cpufetch
    fastfetch
    htop
    tmux
    zellij
    inotify-tools
    usbutils
    pciutils
    dmidecode
    dosfstools
    # download
    wget
    # remote shell
    openssh
    # file search/browse
    bat
    fd
    fzf
    hexyl
    lsd
    ripgrep
    # data processing
    bc
    jq
    scc
    # crypto/tls CLI (cert inspection and generation)
    openssl
    # dev helper CLI
    lazygit
    onefetch
    # DMS generates Pywalfox colours when this CLI is on PATH
    pywalfox-native
    # HTTP/gRPC clients
    httpie
    posting
    grpcurl
    # git
    git
    delta
    git-filter-repo
    gource
  ];
}
