{ ... }:
{
  programs.git = {
    enable = true;
    ignores = [
      ".DS_Store"
      "._*"
      ".Spotlight-V100"
      ".Trashes"
      "*.pyc"
      "venv"
      "node_modules"
      "npm-debug.log"
      ".idea/"
      ".vim/"
      "**/.claude/settings.local.json"
    ];
    # Machine-local settings kept out of the repo, such as user.signingkey
    includes = [ { path = "~/.config/git/local"; } ];
    settings = {
      init.defaultBranch = "main";
      core.editor = "nvim";
      core.autocrlf = "input";
      core.ignorecase = false;
      gpg.format = "ssh";
      gpg.ssh.program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      commit.gpgsign = true;
      diff.external = "difft";
      diff.tool = "difftastic";
      difftool.prompt = false;
      difftool.difftastic.cmd = "difft --colors=always \"$LOCAL\" \"$REMOTE\"";
      pager.difftool = true;
    };
  };
}
