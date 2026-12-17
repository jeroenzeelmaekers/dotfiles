{ lib, pkgs, ... }:
let
  # `defaults write -data` takes hex, and Home Manager's defaults option has no data type
  rexThemesHex = pkgs.runCommand "rex-custom-themes.hex" { } ''
    ${pkgs.xxd}/bin/xxd -p ${../../config/rex/custom-themes.json} | tr -d '\n' > "$out"
  '';

  rexWorktrunkSource = pkgs.fetchFromGitHub {
    owner = "haxybaxy";
    repo = "rex-worktrunk";
    rev = "024d12f2c152a0fbe46b2683e6c19873009b25f9";
    hash = "sha256-nva+LXCM4nCJoJT7TW41kIHcSoGmpqPjz9u7QjxrZ90=";
  };

  rexWorktrunk = pkgs.runCommand "rex-worktrunk" { } ''
        mkdir -p "$out"
        cp -R ${rexWorktrunkSource}/. "$out/"
        chmod -R u+w "$out"

        substituteInPlace "$out/init.lua" \
          --replace-fail '  script = nil,' '  script = nil,
      session_label = nil,' \
          --replace-fail 'end

    local function trim(s)' 'end

    local function session_name(path)
      if M.options.session_label then return M.options.session_label(path) end
      return basename(path)
    end

    local function trim(s)' \
          --replace-fail '  local name = basename(path)' '  local name = session_name(path)' \
          --replace-fail '  local session_id = find_session(basename(path))' '  local session_id = find_session(session_name(path))' \
          --replace-fail '  local known = { layout = true, script = true }' '  local known = { layout = true, script = true, session_label = true }'
  '';
in
{
  xdg.configFile."rex/init.lua".source = ../../config/rex/init.lua;

  xdg.configFile."rex/rex-worktrunk".source = rexWorktrunk;

  xdg.configFile."worktrunk/config.toml".text = ''
    worktree-path = "~/rex/worktrees/{{ repo }}/{{ branch | sanitize }}"
  '';

  # Rex has no config-file equivalent for these yet; the key names are undocumented
  targets.darwin.defaults."com.superlogical.rex" = {
    "Workspace.lightThemeID" = "custom-6A6BA48A-2975-4863-A7CD-906A6FE0E83A";
    "Workspace.darkThemeID" = "custom-5ECCF255-C6EE-44CC-8F22-F1B037C99E0D";
    "Workspace.interfaceStyle" = "blendTheme";
    "Workspace.tabStyle" = "vertical";
    "Workspace.tabsFillAvailableSpace" = true;
    "Workspace.tabIconCount" = 3;
    "Workspace.tabIconTintMode" = "off";
    "Workspace.toolbarBehavior" = "alwaysShow";
    "Workspace.sidebarPosition" = "left";
    "Workspace.sidebarShowsActivity" = false;
    "Workspace.activityGrouping" = "priority";
    "Workspace.appIcon" = "default";
    "Workspace.appIconVisibility" = "dockOnly";
    "Workspace.shellIconTheme" = "themed";
    "Workspace.floatingTaskbarCorner" = "bottom-right";
    "Workspace.paneDensity" = "comfortable";
    "Workspace.paneHeaderVisibility" = "always";
    "Workspace.showsPaneHeaders" = true;
    "Workspace.showsActivePaneBorder" = true;
    "Workspace.activePaneBorderColor" = "green";
    "Workspace.inactivePaneFadeMode" = "both";
    "Workspace.usesPaneGlass" = true;
    "Workspace.usesStandardInactiveWindowPaneStyles" = false;
    "Workspace.smoothResizeEnabled" = true;
    "Workspace.sshAgentChoice" = "1password";
    "Workspace.terminalFontName" = "OpenMono Nerd";
    "Workspace.terminalFontPointSize" = 14.0;
    "Workspace.terminalCellHeightPercent" = 0.0;
    "Workspace.terminalPaddingX" = 5.0;
    "Workspace.terminalPaddingY" = 1.0;
    "Workspace.terminalAllowsLigatures" = true;
    "Workspace.terminalFontSmoothing" = true;
    "Workspace.terminalImproveTextContrast" = false;
    "Workspace.terminalCopyOnSelect" = false;
    "Workspace.terminalSelectionRoundedCorners" = true;
    "Workspace.terminalSmoothScrolling" = true;
    "Workspace.terminalUseThemePalette" = false;
    "Workspace.terminalUsesDisplayP3" = false;
  };

  # Rex only stores themes in its preferences; edits made in the app are overwritten on switch
  home.activation.rexCustomThemes = lib.hm.dag.entryAfter [ "setDarwinDefaults" ] ''
    run /usr/bin/defaults write com.superlogical.rex Workspace.customThemes -data "$(< ${rexThemesHex})"
  '';
}
