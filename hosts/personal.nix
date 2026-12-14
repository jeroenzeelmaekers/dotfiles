{ ... }:
{

  system.primaryUser = "jeroen";
  users.users.jeroen.home = "/Users/jeroen";
  power.sleep.computer = "never";

  programs.nix-plist-manager.options.applications.systemSettings = {
    general.softwareUpdate = {
      automaticallyDownloadNewUpdatesWhenAvailable = true;
      automaticallyInstallApplicationUpdatesFromTheAppStore = true;
      automaticallyInstallMacOSUpdates = true;
      automaticallyInstallSystemDataFilesAndSecurityUpdates = true;
    };

    network.firewall = {
      firewall = true;
      options = {
        automaticallyAllowBuiltInSoftwareToReceiveIncomingConnections = true;
        automaticallyAllowDownloadedSignedSoftwareToReceiveIncomingConnections = true;
        blockAllIncomingConnections = false;
        enableStealthMode = false;
      };
    };

    privacyAndSecurity.analyticsAndImprovements = {
      shareMacAnalytics = false;
      shareWithAppDevelopers = false;
    };
  };

  homebrew.casks = [
    "1password"
    "cleanshot"
    "discord"
    "figma"
    "helium-browser"
    "pixelsnap"
    "protonvpn"
    "rapidapi"
    "skim"
    "spotify"
    "tableplus"
    "tailscale-app"
    "android-studio"
    "tinycast"
    "netnewswire"
    "openlogi"
    "claude-code"
    "anomalyco/tap/spaceman"
    "rex-app"
  ];
  homebrew.taps = [
    { name = "anomalyco/tap"; trusted = true; }
    { name = "abue-ammar/tinycast"; trusted = true; }
  ];

  homebrew.brews = [
    "xcodes"
    "anomalyco/tap/opencode-v2"
    "fastfetch"
    "gh"
  ];

  homebrew.masApps = {
    "1Password for Safari" = 1569813296;
    "AdBlock Pro" = 1018301773;
    "Dark Reader for Safari" = 1438243180;
    "Dato" = 1470584107;
    "Vimari" = 1480933944;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "pre-nix";

    users.jeroen = { lib, pkgs, ... }: {
      imports = [
        ../modules/home
        ../profiles/personal.nix
      ];

      home.activation.setDefaultBrowser = lib.hm.dag.entryAfter [ "installPackages" ] ''
        run ${pkgs.duti}/bin/duti -s net.imput.helium http || warnEcho "Failed to set default http handler"
        run ${pkgs.duti}/bin/duti -s net.imput.helium https || warnEcho "Failed to set default https handler"
      '';

      home = {
        packages = [ pkgs.duti ];
        username = "jeroen";
        homeDirectory = "/Users/jeroen";
        stateVersion = "26.05";
      };

      programs.starship.settings.hostname.format = "[mac-mini]($style) in ";
    };
  };
}
