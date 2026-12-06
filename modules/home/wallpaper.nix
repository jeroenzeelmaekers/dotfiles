{ pkgs, ... }:
let
  # macOS shuffles each display independently, so pick one photo and set it on every screen ourselves
  wallpapers = builtins.path {
    path = ../../assets/wallpapers;
    name = "wallpapers";
  };

  shuffle = pkgs.writeShellScript "wallpaper-shuffle" ''
    set -euo pipefail
    current="$(${pkgs.desktoppr}/bin/desktoppr 0 2>/dev/null || true)"
    files=()
    for f in ${wallpapers}/*; do
      [ "$f" != "$current" ] && files+=("$f")
    done
    pick="''${files[RANDOM % ''${#files[@]}]}"
    ${pkgs.desktoppr}/bin/desktoppr "$pick"
  '';
in
{
  launchd.agents.wallpaper-shuffle = {
    enable = true;
    config = {
      ProgramArguments = [ "${shuffle}" ];
      RunAtLoad = true;
      StartInterval = 3600;
    };
  };
}
