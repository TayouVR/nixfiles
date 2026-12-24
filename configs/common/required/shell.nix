{
  lib,
  pkgs,
  ...
}:

{
  environment.pathsToLink = [ "/share/zsh" ];
  users.defaultUserShell = pkgs.zsh;
  programs.zsh = {
    enable = true;

    enableCompletion = true;
    enableBashCompletion = true;
    syntaxHighlighting.enable = true;
    autosuggestions.enable = true;

    interactiveShellInit = ''
      bindkey "^[[H"    beginning-of-line
      bindkey "^[[F"    end-of-line
      bindkey "^[[3~"   delete-char
      bindkey "^[[1;5C" forward-word
      bindkey "^[[1;5D" backward-word
      bindkey "^[[3;5~" kill-word
      bindkey "^H"      backward-kill-word
    '';

    shellAliases = {
      rb = "sudo nixos-rebuild switch --flake $FLAKE_DIR --log-format internal-json -v |& ${lib.getExe pkgs.nix-output-monitor} --json";
      nix-conf = "$EDITOR $FLAKE_DIR/flake.nix";

      # Replace ls with eza
      ls = "${lib.getExe pkgs.eza} --color=always --group-directories-first --icons=always"; # preferred listing
      la = "${lib.getExe pkgs.eza} -a --color=always --group-directories-first --icons=always";  # all files and dirs
      ll = "${lib.getExe pkgs.eza} -al --color=always --group-directories-first --icons=always";  # long format
      lt = "${lib.getExe pkgs.eza} -aT --color=always --group-directories-first --icons=always"; # tree listing
      "l." = "${lib.getExe pkgs.eza} -a | grep -e '^\.'";                                 # show only dotfiles
    };

    histSize = 10000;
  };

  environment.systemPackages = [
    pkgs.bat
    pkgs.eza
  ];

  environment.variables = {
    BAT_PAGING = "never"; # I don't like having a pager when using bat, I can always activate it myself using | less -RF, or by passing -P="auto"
  };
}
