{ pkgs, ... }:

{
  programs.opencode = {
    enable = true;
    package = pkgs.llm-agents.opencode2;
    context = ''
      For any file search or grep in the current git-indexed directory, use fff tools.
      Include the known directory or module in the first search. Use definitions_only
      for declarations. Read more source only when the returned lines need context.
    '';
    settings.mcp.servers.fff = {
      type = "local";
      command = [ "${pkgs.fff-mcp}/bin/fff-mcp" ];
    };
  };
}
