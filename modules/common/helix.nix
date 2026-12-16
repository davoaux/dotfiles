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
        default-yank-register = "+";
        file-explorer.git-ignore = true;
        file-picker.git-ignore = true;
        lsp.display-progress-messages = true;
        scrolloff = 5;
      };

      keys.normal = {
        "F4" = ":toggle-option soft-wrap.enable";

        space = {
          q = ":buffer-close";
        };

        # mappings for markdown tasks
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
