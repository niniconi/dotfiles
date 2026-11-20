# home-manager ssh client, driven by the profiles ssh.hosts entries.
{ ... }:

{
  imports = [
    ../../home/common/optional/ssh.nix
  ];
}
