{ pkgs, ... }:

{
  programs.helix = {
    enable = true;

    extraPackages = with pkgs; [
      shellcheck
      shfmt

      # language servers
      bash-language-server
      gopls
      jdt-language-server
      lua-language-server
      nil
    ];

    settings = {
      theme = {
        light = "gruvbox_light";
        dark = "gruvbox";
      };

      editor = {
        auto-pairs = true;
        cursorline = false;
        default-yank-register = "+";
        file-explorer.git-ignore = true;
        file-picker.git-ignore = true;
        line-number = "absolute";
        lsp.display-progress-messages = true;
        mouse = true;
        scrolloff = 5;
        search.smart-case = true;
        soft-wrap.enable = false;
        true-color = true;

        whitespace = {
          render = "none";
          characters = {
            tab = "»";
            tabpad = "-";
            newline = "↲";
            space = "·";
          };
        };
      };

      keys.normal = {
        "F5" = ":toggle-option whitespace.render all none";
        "F4" = ":toggle-option soft-wrap.enable";

        up = "no_op";
        down = "no_op";
        left = "no_op";
        right = "no_op";

        space = {
          q = ":buffer-close";
        };

        # task file commands
        t = {
          t = ":insert-output printf -- '- [ ] '";
          d = ":insert-output printf '# %%s\\n\\n' \"$(date +%%Y-%%m-%%d)\"";
          c = [
            "extend_line_below"
            ":pipe awk '{ if (index($0, \"[ ]\")) sub(/\\[ \\]/, \"[x]\"); else if (index($0, \"[x]\")) sub(/\\[x\\]/, \"[ ]\"); else if (index($0, \"[X]\")) sub(/\\[X\\]/, \"[ ]\"); print }'"
            "collapse_selection"
          ];
        };

      };
    };
  };
}
