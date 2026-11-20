# home-manager desktop set: the applications that need a graphical session.
{ ... }:

{
  imports = [
    ../../home/common/optional/kitty.nix
    ../../home/common/optional/niri.nix
    ../../home/common/optional/hyprland.nix
    ../../home/common/optional/ranger.nix
    ../../home/common/optional/firefox.nix
  ];
}
