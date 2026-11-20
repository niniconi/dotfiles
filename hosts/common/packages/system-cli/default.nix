# system-cli - command line tools every machine can use, headless included
{ ... }:

{
  imports = [
    ../system/base-cli.nix
    ../system/fs.nix
    ../system/nixos.nix
  ];
}
