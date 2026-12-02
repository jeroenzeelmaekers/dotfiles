{ pkgs, ... }:
{
  nix.package = pkgs.nixVersions.stable;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    interval = { Hour = 3; Minute = 0; };
    options = "--delete-old";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;

  programs.nix-plist-manager = {
    enable = true;
    options.applications.systemSettings.lockScreen = {
      loginWindowShows = "List of users";
      messageWhenLocked = "";
      showPasswordHints = false;
      showTheSleepRestartAndShutDownButtons = true;
    };
  };

  system.defaults = {
    NSGlobalDomain = {
      ApplePressAndHoldEnabled = false;
    };

    dock = {
      persistent-apps = [ ];
      persistent-others = [ ];
    };

    finder = {
      FXPreferredViewStyle = "icnv";
    };

    loginwindow = {
      HideUserAvatarAndName = true;
    };

  };

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      upgrade = false;
    };

    brews = [
      "docker"
      "mole"
      "tree-sitter-cli"
    ];

    global.autoUpdate = false;
  };

  environment.systemPackages = with pkgs; [
    git
    neovim
    zsh
    zsh-completions
  ];

  fonts.packages = [
    (pkgs.runCommand "custom-fonts" { } ''
      mkdir -p $out/share/fonts/truetype
      cp ${../../assets/fonts}/*.ttf $out/share/fonts/truetype/
    '')
  ];

  programs.zsh.enable = true;
}
