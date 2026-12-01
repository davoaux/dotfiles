{ buildGoModule }:

buildGoModule {
  pname = "theme";
  version = "0.1.0";

  src = ./.;

  vendorHash = null;
}
