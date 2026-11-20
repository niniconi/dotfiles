# The server role: headless, no display stack and no desktop applications.
# A host imports this and adds its hardware, boot, disk layout and accounts.
{ ... }:

{
  imports = [
    ../dotfiles.nix
    ../sops.nix
    ../../hosts/common/base
    ../../hosts/common/net/networkd.nix
    ../../hosts/common/optional/security-hardening.nix
    ../../hosts/common/optional/ssh.nix
    ../../hosts/common/packages/nixpkgs-config.nix
    ../../hosts/common/packages/system-cli
    ../../hosts/common/packages/network-tools
    ../../hosts/common/packages/dev
    ../../hosts/common/packages/virtual/docker.nix
  ];
}
