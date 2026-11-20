# home-manager editor set: neovim and tmux.
{ ... }:

{
  imports = [
    ../../home/common/optional/neovim.nix
    ../../home/common/optional/tmux.nix
  ];
}
