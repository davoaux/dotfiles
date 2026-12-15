{
  pkgs,
  lib,
  config,
  ...
}:

let
  homeDir = config.home.homeDirectory;

  pure = pkgs.fishPlugins.pure;
  autopair = pkgs.fishPlugins.autopair;

  projectsDirs = lib.escapeShellArgs (
    [ "${homeDir}/Development" ]
    ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin "${homeDir}/IdeaProjects"
  );
in
{
  programs.fish = {
    enable = true;

    # When fish is the login shell nothing else adds the Nix profile to PATH, so
    # do it here.
    loginShellInit = ''
      if not set -q __ETC_PROFILE_NIX_SOURCED
        and test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
        source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
      end
    '';

    interactiveShellInit = ''
      set fish_greeting

      fish_vi_key_bindings insert
      set -g fish_escape_delay_ms 10

      set --prepend fish_function_path ${pure}/share/fish/vendor_functions.d
      source ${pure}/share/fish/vendor_functions.d/_pure_prompt_new_line.fish
      source ${pure}/share/fish/vendor_conf.d/pure.fish
      set -g pure_symbol_prompt '$'
      set -g pure_symbol_reverse_prompt '<$>'

      set --prepend fish_function_path ${autopair}/share/fish/vendor_functions.d
      source ${autopair}/share/fish/vendor_conf.d/autopair.fish
    '';

    shellAliases = {
      l = "ls -lah";
      rm = "rm -i";
      k = "kubectl";
      fonts = "fc-list : family | sort | uniq | fzf";
    };

    functions = {
      docker-stop-all = {
        description = "Stop every Docker container";
        body = "docker stop (docker ps -a -q)";
      };

      docker-remove-all = {
        description = "Remove every Docker container";
        body = "docker rm (docker ps -a -q)";
      };

      nixdev = {
        description = "Enter a Nix development shell";
        body = "nix develop -c $SHELL $argv";
      };

      nixswitch = {
        description = "Switch to this host's Home Manager configuration";
        body = "home-manager switch --flake ${config.dotfiles.dir}#(hostname -s)";
      };

      projects = {
        description = "Jump to a project";
        body = ''
          set -l project (begin
            fd . ${projectsDirs} --max-depth 1
            echo ${lib.escapeShellArg config.dotfiles.dir}
          end | fzf)
          test -n "$project"; and cd "$project"
        '';
      };

      todo = {
        description = "Edit the first TODO file";
        body = ''
          set -l todoFile (ls ${homeDir}/Development/memory/TODO.md ${homeDir}/TODO.md 2>/dev/null | head -n 1)
          test -n "$todoFile"; and hx "$todoFile"
        '';
      };
    };
  };

  home.sessionVariables.SHELL = "${config.home.profileDirectory}/bin/fish";

  # Print instructions to set fish as login shell if on macOS
  home.activation = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    fishLoginShellHint = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      fishShell="${config.home.profileDirectory}/bin/fish"
      loginShell="$(/usr/bin/dscl . -read "${homeDir}" UserShell 2>/dev/null | /usr/bin/awk '{print $2}')"

      if [[ "$loginShell" != "$fishShell" ]]; then
        warnEcho "fish is not your login shell yet. Run these once:"
        if ! /usr/bin/grep -qxF "$fishShell" /etc/shells; then
          warnEcho "  echo \"$fishShell\" | sudo tee -a /etc/shells"
        fi
        warnEcho "  chsh -s \"$fishShell\""
      fi
    '';
  };
}
