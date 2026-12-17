{ pkgs, ... }:
let
  toml = pkgs.formats.toml { };
  route = workspace: bundle_id: {
    inherit bundle_id workspace;
    action = "route";
  };
  float = bundle_id: {
    inherit bundle_id;
    action = "float";
  };
in
{
  programs.git.settings.user = {
    name = "Jeroen Zeelmaekers";
    email = "jeroen.zeelmaekers@ae.be";
  };

  programs.ssh.settings."ssh.dev.azure.com" = {
    IdentityFile = "~/.ssh/azure-q8.pub";
    IdentitiesOnly = true;
  };

  xdg.configFile."1Password/ssh/agent.toml".source = toml.generate "agent.toml" {
    ssh-keys = [
      { vault = "Personal"; }
      { vault = "Q8"; }
    ];
  };

  home.file."Library/Application Support/Spaceman/config.toml".source = toml.generate "spaceman.toml" {
    version = 1;

    settings = {
      menu_bar_icon = "off";
      mouse_follows_focus = "window";
      hud = false;
      gaps = {
        inner = 10;
        top = 6;
        bottom = 10;
        left = 10;
        right = 10;
      };
    };

    labs.menu_bar_icon_style = true;

    rules = [
      (route 1 "com.google.Chrome")
      (route 1 "com.apple.Safari")
      (route 2 "com.superlogical.rex")
      (route 3 "com.microsoft.teams2")
      (route 4 "com.apple.mail")
      (route 5 "com.spotify.client")
      (float "com.apple.finder")
    ];

    # "secondary" is whichever external display is connected, so this survives monitor swaps
    workspaces = map (workspace: {
      inherit workspace;
      monitor = "secondary";
    }) [ 3 4 5 ];
  };
}
