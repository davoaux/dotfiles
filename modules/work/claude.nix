{ pkgs, ... }:

let
  brewPrefix = "/opt/homebrew";
  codegraph = pkgs.llm-agents.codegraph;
in
{
  home.packages = [ codegraph ];

  programs.claude-code = {
    enable = true;
    package = pkgs.llm-agents.claude-code;
    context = ''
      For any file search or grep in the current git-indexed directory, use fff tools.
      Include the known directory or module in the first search. Use definitions_only
      for declarations. Read more source only when the returned lines need context.
    '';
    mcpServers = {
      fff = {
        command = "${pkgs.fff-mcp}/bin/fff-mcp";
      };
      codegraph = {
        command = "${codegraph}/bin/codegraph";
        args = [
          "serve"
          "--mcp"
        ];
      };
    };
    settings = {
      apiKeyHelper = "${brewPrefix}/bin/claude-nerd-completion";
      editorMode = "vim";
      extraKnownMarketplaces = {
        claude-plugin-marketplace = {
          source = {
            source = "git";
            url = "git@source.datanerd.us:commune/claude-plugin-marketplace.git";
          };
        };
      };
      enabledPlugins = {
        "nr@claude-plugin-marketplace" = true;
      };
    };
  };
}
