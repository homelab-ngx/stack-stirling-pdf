{ pkgs, ... }:

# Stirling-PDF from nixpkgs' module.
#
# nixpkgs has two builds. stirling-pdf-free is Stirling-PDF's MIT part and
# comes from the binary cache. stirling-pdf adds its proprietary module
# (login, OAuth2/OIDC sign-in, user accounts) under an unfree license, so
# no cache holds it and every host would compile it from source. This stack
# uses the free build: no login and no database. The files it writes to
# /var/lib/private/stirling-pdf (a generated settings file, logs) are made
# again at start, so the stack has nothing to back up.

{
  services.stirling-pdf = {
    enable = true;
    package = pkgs.stirling-pdf-free;
    environment = {
      # Caddy and the health probe reach it on the stack's address.
      SERVER_ADDRESS = "0.0.0.0";
      SERVER_PORT = 8080;
      # No usage reports, and no first-start question about them.
      SYSTEM_ENABLEANALYTICS = false;
    };
  };
}
