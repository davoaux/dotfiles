{ ... }:

{
  # Note that in order to avoid the missing system issue we'll need to run
  # home-manager switch with the HOMEBREW_DEVELOPER=1 env
  homebrew = {
    taps = [
      # New Relic internal development tools
      {
        name = "newrelic/commune";
        repo = "git@source.datanerd.us:commune/newrelic-homebrew";
      }
      # Needed for newrelic/commune/newrelic-vault
      {
        name = "hashicorp/tap";
        repo = "git@github.com:hashicorp/homebrew-tap.git";
      }
    ];
    formulae = [ "newrelic/commune/newrelic-vault" ];
  };
}
