# network-tools - diagnostics and tunnelling, none of it graphical
{ ... }:

{
  imports = [
    ../network/diagnostics.nix
    ../network/traffic.nix
    ../network/proxy-vpn.nix
  ];
}
