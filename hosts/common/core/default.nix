# Compatibility aggregator: what used to be one file is now three leaves.
# New configurations should import the leaves they need instead of this.
{ ... }:

{
  imports = [
    ../base
    ../display/x11.nix
    ../net/networkmanager.nix
  ];
}
