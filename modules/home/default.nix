{ lib, ... }:
{
  imports = [
    ./packages.nix
    ./colima.nix
    ./shell.nix
    ./git.nix
    ./ssh.nix
    ./starship.nix
    ./bat.nix
    ./lazygit.nix
    ./yazi.nix
    ./neovim.nix
    ./rex.nix
    ./opencode.nix
    ./claude.nix
    ./macos-settings.nix
    ./app-settings.nix
    ./wallpaper.nix
  ];

  xdg.enable = true;

  home.activation.configureSpotlight = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    /usr/bin/defaults -currentHost write com.apple.Spotlight MenuItemHidden -int 1
  '';

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };
}
