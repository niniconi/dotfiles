# X11 keyboard layout. Only meaningful on a machine that runs a display server.
{ config, ... }:

{
  services.xserver.xkb = {
    layout = config.dotfiles.xkbLayout;
    variant = config.dotfiles.xkbVariant;
  };
}
