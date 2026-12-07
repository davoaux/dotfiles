{ pkgs, config, ... }:

let
  utils = import ../lib/utils.nix;
  cfBundle = "${config.home.homeDirectory}/.config/nix/ca-bundle-cf.crt";
in
{
  imports = utils.modulesFrom [
    "fonts"
    "ghostty"
    # "idea"
    "work" # all files within the module except git.nix are commented out
  ];

  home = {
    username = "druizaranda";
    homeDirectory = "/Users/druizaranda";
    packages = with pkgs; [
      gh
      nodejs
      temurin-bin-17 # should be replced with https://github.com/nix-community/nix-direnv
    ];

    sessionVariables = {
      # Trusts Cloudflare Gateway TLS inspection so Nix/Git (including  eval-time `builtins.fetchTree` fetches) avoids OpenSSL error 19.
      # Refresh/setup:
      # 1. Extract chain: openssl s_client -showcerts -servername codeberg.org -connect codeberg.org:443 </dev/null 2>/dev/null | awk '/BEGIN CERTIFICATE/,/END CERTIFICATE/ { if (/BEGIN CERTIFICATE/) { n++ }; out = sprintf("/tmp/cf-extract/cert-%02d.pem", n); print > out }'
      # 2. Save "Cloudflare Managed G1" cert to ~/.config/nix/cloudflare-gateway-ca.pem and combine:
      #    cat /nix/var/nix/profiles/default/etc/ssl/certs/ca-bundle.crt ~/.config/nix/cloudflare-gateway-ca.pem > ~/.config/nix/ca-bundle-cf.crt && rm -rf /tmp/cf-extract
      # 3. Export NIX_SSL_CERT_FILE/SSL_CERT_FILE/GIT_SSL_CAINFO (and set on nix-daemon if needed).
      NIX_SSL_CERT_FILE = cfBundle;
      SSL_CERT_FILE = cfBundle;
      GIT_SSL_CAINFO = cfBundle;

      JAVA_HOME = "${pkgs.temurin-bin-17}";
    };
  };
}
