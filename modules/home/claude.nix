{ config, ... }:
let
  claudeDirectory = "${config.home.homeDirectory}/github/jeroenzeelmaekers/dotfiles/config/claude";
  link = path: config.lib.file.mkOutOfStoreSymlink "${claudeDirectory}/${path}";
in
{
  home.file.".claude/settings.json" = {
    source = link "settings.json";
    force = true;
  };

  home.file.".claude/hooks/strip-comments.mjs" = {
    source = link "hooks/strip-comments.mjs";
    force = true;
  };
}
