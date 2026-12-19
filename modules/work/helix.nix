{ pkgs, ... }:

let
  # Eclipse JDT refuses a source dir nested inside another. Exclude the nested
  # dir from the parent. Patterns are relative to each srcDir, so the nested dir
  # itself is unaffected
  jdtlsInitScript = pkgs.writeText "jdtls-init.gradle" ''
    allprojects {
      pluginManager.withPlugin('java') {
        sourceSets.main.java.exclude 'generated/**'
      }
    }
  '';
in
{
  programs.helix = {
    extraPackages = with pkgs; [
      jdt-language-server
    ];

    languages.language-server.jdtls.config = {
      java = {
        # Run the Gradle import with JDK 21 (the project's target) instead of
        # the JDK jdtls itself runs on, which the Gradle wrapper may not support.
        import.gradle = {
          enabled = true;
          java.home = "${pkgs.temurin-bin-21}";
          # Only applied during jdtls's own import, never regular builds.
          arguments = "--init-script ${jdtlsInitScript}";
        };
        configuration.runtimes = [
          {
            name = "JavaSE-21";
            path = "${pkgs.temurin-bin-21}";
            default = true;
          }
        ];
      };
    };
  };
}
