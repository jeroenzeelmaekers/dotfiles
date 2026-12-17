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
      "com.apple.trackpad.scaling" = 2.5;
    };

    ".GlobalPreferences"."com.apple.mouse.scaling" = 0.875;

    dock = {
      persistent-apps = [ ];
      persistent-others = [ ];
    };

    finder = {
      FXPreferredViewStyle = "icnv";
      FXDefaultSearchScope = "SCcf";
      FXRemoveOldTrashItems = true;
      NewWindowTarget = "Home";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
      ShowRemovableMediaOnDesktop = true;
    };

    desktopservices = {
      DSDontWriteNetworkStores = true;
      DSDontWriteUSBStores = true;
    };

    screencapture = {
      location = "~/Pictures/Screenshots";
      target = "file";
    };

    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
    };

    WindowManager = {
      EnableTilingByEdgeDrag = true;
      EnableTiledWindowMargins = false;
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
      "mole"
    ];

    global.autoUpdate = false;
  };

  environment.systemPackages = with pkgs; [
    zsh
    zsh-completions
  ];

  fonts.packages = [
    (pkgs.runCommand "custom-fonts" { } ''
      mkdir -p $out/share/fonts/truetype
      cp ${../../assets/fonts}/*.ttf $out/share/fonts/truetype/
    '')
  ];

  security.pam.services.sudo_local.touchIdAuth = true;

  programs.zsh.enable = true;
}
