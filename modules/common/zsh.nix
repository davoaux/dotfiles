{
  pkgs,
  lib,
  config,
  ...
}:

let
  homeDir = config.home.homeDirectory;
in
{
  # provides prompt_pure_setup on the fpath
  home.packages = [ pkgs.pure-prompt ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    dotDir = "${config.xdg.configHome}/zsh";

    defaultKeymap = "viins";
    envExtra = ''
      export KEYTIMEOUT=1
    '';

    history = {
      path = "${homeDir}/.histfile";
      size = 5000;
      save = 5000;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
    };

    autocd = false;

    plugins = [
      {
        name = "zsh-autopair";
        src = pkgs.zsh-autopair;
        file = "share/zsh/zsh-autopair/autopair.zsh";
      }
    ];

    initContent =
      let
        zshBeforeComp = lib.mkOrder 550;
        zshGeneral = lib.mkOrder 1000;

        autopairCfg = zshGeneral "autopair-init";
        completionCfg = zshBeforeComp ''
          zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
        '';
        purePromptCfg = lib.mkMerge [
          (zshBeforeComp ''
            PURE_PROMPT_SYMBOL="$"
            PURE_PROMPT_VICMD_SYMBOL="<$>"
          '')
          (zshGeneral ''
            autoload -U promptinit; promptinit
            prompt pure
          '')
        ];
      in
      lib.mkMerge [
        autopairCfg
        completionCfg
        purePromptCfg
      ];

    shellAliases =
      let
        projectsDirs = lib.escapeShellArgs (
          [ "${homeDir}/Development" ]
          ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin "${homeDir}/IdeaProjects"
        );
        todoFile = "$(ls ${homeDir}/Development/memory/TODO.md ${homeDir}/TODO.md 2>/dev/null | head -n 1)";
      in
      {
        ls = "ls --color=auto";
        l = "ls -lah";
        rm = "rm -i";
        k = "kubectl";
        docker-stop-all = "docker stop $(docker ps -a -q)";
        docker-remove-all = "docker rm $(docker ps -a -q)";
        fonts = "fc-list : family | sort | uniq | fzf";
        nixdev = "nix develop -c $SHELL \"$@\"";
        nixswitch = "home-manager switch --flake ${config.dotfiles.dir}#$(hostname -s)";
        projects = "cd \"$( (fd . ${projectsDirs} --max-depth 1; echo ${lib.escapeShellArg config.dotfiles.dir}) | fzf)\"";
        todo = "hx ${todoFile}";
      };

  };
}
