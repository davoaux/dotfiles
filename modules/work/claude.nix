{ pkgs, ... }:

let
  brewPrefix = "/opt/homebrew";
in
{
  programs.claude-code = {
    enable = true;
    package = pkgs.llm-agents.claude-code;
    mcpServers = {
      fff = {
        command = "${pkgs.fff-mcp}/bin/fff-mcp";
      };
    };
    settings = {
      apiKeyHelper = "${brewPrefix}/bin/claude-nerd-completion";
    };
  };
}
