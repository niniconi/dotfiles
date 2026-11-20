# Builders for a consuming flake. They assemble the same module set this
# repository uses for its own hosts, so the two cannot drift apart.
{ inputs, overlays }:

let
  inherit (inputs.nixpkgs) lib;

  # A role is the only place that knows what a whole machine looks like: it
  # picks leaves and a home set. `desktop` is what this repository deploys.
  roles = {
    desktop = {
      nixos = ../modules/nixos/desktop.nix;
      home = [ ../modules/home/default.nix ];
    };
    server = {
      nixos = ../modules/nixos/server.nix;
      home = [
        ../modules/home/core.nix
        ../modules/home/editor.nix
        ../modules/home/ssh.nix
      ];
    };
  };

  # Leaves hold one concern each. They never import one another; a role or a
  # caller's `modules` list is what combines them.
  leaf = {
    net = {
      networkd = ../hosts/common/net/networkd.nix;
      networkmanager = ../hosts/common/net/networkmanager.nix;
    };
    display = {
      x11 = ../hosts/common/display/x11.nix;
      niri = ../hosts/common/optional/niri.nix;
      dms = ../hosts/common/optional/dms.nix;
      fcitx5 = ../hosts/common/optional/input-method.nix;
      valent = ../hosts/common/optional/valent.nix;
    };
    packages = {
      system = ../hosts/common/packages/system;
      system-cli = ../hosts/common/packages/system-cli;
      system-gui = ../hosts/common/packages/system-gui;
      network = ../hosts/common/packages/network;
      network-tools = ../hosts/common/packages/network-tools;
      browsers = ../hosts/common/packages/browsers;
      remote-desktop = ../hosts/common/packages/remote-desktop;
      dev = ../hosts/common/packages/dev;
      docs = ../hosts/common/packages/docs;
      security = ../hosts/common/packages/security;
      gui = ../hosts/common/packages/gui;
      virtual = ../hosts/common/packages/virtual;
      ai = ../hosts/common/packages/ai;
      mobile = ../hosts/common/packages/mobile;
      fonts = ../hosts/common/packages/fonts.nix;
      oversized = ../hosts/common/packages/oversized.nix;
      nixpkgs-config = ../hosts/common/packages/nixpkgs-config.nix;
    };
    optional = {
      ssh = ../hosts/common/optional/ssh.nix;
      sing-box = ../hosts/common/optional/sing-box.nix;
      wireguard = ../hosts/common/optional/wireguard.nix;
      security-hardening = ../hosts/common/optional/security-hardening.nix;
      programs = ../hosts/common/optional/programs.nix;
      impermanence = ../hosts/common/optional/impermanence.nix;
      swap = ../hosts/common/optional/swap.nix;
      wireshark = ../hosts/common/optional/wireshark.nix;
    };
    home = {
      core = ../modules/home/core.nix;
      editor = ../modules/home/editor.nix;
      desktop = ../modules/home/desktop.nix;
      ssh = ../modules/home/ssh.nix;
    };
  };

  known = kind: lib.concatStringsSep ", " (builtins.attrNames leaf.${kind});

  pick =
    kind: names:
    map (
      name:
      leaf.${kind}.${name} or (throw "mkModules: unknown ${kind} leaf '${name}'. Known: ${known kind}")
    ) names;

  # `mkDefault` throughout so a caller can override any of it from extraModules.
  sopsSettings =
    {
      hostName,
      withSecrets,
      secretsDir,
    }:
    {
      enable = lib.mkDefault withSecrets;
      defaultFile = lib.mkIf (withSecrets && secretsDir != null) (
        lib.mkDefault (secretsDir + "/hosts/${hostName}/secrets.yaml")
      );
      ageKeyPaths = lib.mkDefault (lib.optionals withSecrets [ "/etc/ssh/ssh_host_ed25519_key" ]);
    };

  # The caller's secrets module is imported for them when it exists, so a
  # deployment repo only has to create `secrets/default.nix` and point
  # `secretsDir` at it — the same thing this repository's own flake does.
  secretsModules =
    {
      withSecrets,
      secretsDir,
    }:
    let
      module = if secretsDir == null then null else secretsDir + "/default.nix";
    in
    lib.optional (withSecrets && module != null && builtins.pathExists module) module;

  mkDotfilesModule =
    {
      hostName,
      users ? { },
      diskDevice ? "",
      withSecrets ? false,
      secretsDir ? null,
    }:
    {
      imports = [ ../modules/dotfiles.nix ];

      dotfiles = {
        inherit hostName users diskDevice;
        sops = sopsSettings { inherit hostName withSecrets secretsDir; };
      };

      # impermanence and pwndbg are pinned by this flake, not by the caller.
      _module.args.inputs = inputs;
    };
in
{
  inherit roles leaf mkDotfilesModule;

  # The whole machine, wired the way this repository's own hosts are. `role`
  # picks a preset; `modules` names leaves explicitly and overrides the preset.
  mkModules =
    {
      hostName,
      users ? { },
      diskDevice ? "",
      withSecrets ? false,
      secretsDir ? null,
      role ? "desktop",
      modules ? null,
      extraModules ? [ ],
    }:
    let
      preset =
        roles.${role}
          or (throw "mkModules: unknown role '${role}'. Known: ${lib.concatStringsSep ", " (builtins.attrNames roles)}");

      chosen =
        if modules == null then
          preset
        else
          {
            nixos = {
              imports =
                lib.optional (modules.base or true) ../hosts/common/base
                ++ pick "net" (modules.net or [ "networkd" ])
                ++ pick "display" (modules.display or [ ])
                ++ pick "packages" (modules.packages or [ "system-cli" ])
                ++ pick "optional" (modules.optional or [ "ssh" ]);
            };
            home = pick "home" (modules.home or [ "core" ]);
          };
    in
    [
      inputs.disko.nixosModules.disko
      inputs.lanzaboote.nixosModules.lanzaboote
      inputs.sops-nix.nixosModules.sops
      inputs.impermanence.nixosModules.impermanence
      chosen.nixos
      { nixpkgs.overlays = overlays; }
      (mkDotfilesModule {
        inherit
          hostName
          users
          diskDevice
          withSecrets
          secretsDir
          ;
      })
      (
        { config, ... }:
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users = lib.mapAttrs (userName: userConf: {
              imports = chosen.home ++ lib.optional ((userConf.home or null) != null) userConf.home;
              home = {
                username = lib.mkDefault userName;
                homeDirectory = lib.mkDefault "/home/${userName}";
                stateVersion = lib.mkDefault config.dotfiles.stateVersion;
              };
            }) users;
          };
        }
      )
      inputs.home-manager.nixosModules.home-manager
    ]
    ++ secretsModules { inherit withSecrets secretsDir; }
    ++ extraModules;
}
