{ pkgs, ... }:

{
  programs.claude-code = {
    enable = true;
    package = pkgs.llm-agents.claude-code;
    mcpServers = {
      fff = {
        command = "${pkgs.fff-mcp}/bin/fff-mcp";
      };
    };
  };
}
