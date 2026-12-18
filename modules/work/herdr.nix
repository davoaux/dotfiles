{ pkgs, ... }:

{
  home.packages = [
    pkgs.llm-agents.herdr-core
    # Building it from source fails behind the Cloudflare proxy (Zig dep fetch), so this relies
    # on https://cache.numtide.com (see /etc/nix/nix.custom.conf).
    pkgs.llm-agents.herdr-app
  ];

  # Agent skill: points Claude at the version-matched `hc --skill` / `herdr-app --skill` manuals.
  home.file.".claude/skills/herdr/SKILL.md".source = ../../config/claude/skills/herdr/SKILL.md;
}
