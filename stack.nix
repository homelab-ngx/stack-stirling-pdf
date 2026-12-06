{ lib, pkgs, ... }:

# Stirling-PDF from nixpkgs' module.
#
# nixpkgs has two builds. stirling-pdf-free is Stirling-PDF's MIT part and
# comes from the binary cache. stirling-pdf adds its proprietary module
# (login, OAuth2/OIDC sign-in, user accounts) under an unfree license, so
# no cache holds it and every host would compile it from source. This stack
# uses the free build: no login and no database. The files it writes to
# /var/lib/private/stirling-pdf (a generated settings file, logs, empty
# pipeline folders) are made again at start, so it has nothing to back up.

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
      # OCR's language files. Stirling-PDF looks in
      # /usr/share/tesseract-ocr/5/tessdata unless told otherwise.
      TESSDATA_PREFIX = "${pkgs.tesseract}/share/tessdata";
      # Office files go to PDF through unoconvert when it exists, and
      # LibreOffice's soffice when that fails. nixpkgs has no unoconvert, and
      # a command named unoconvert first waits 15 s for a unoserver, so this
      # one fails at once and soffice does the work.
      SYSTEM_CUSTOMPATHS_OPERATIONS_UNOCONVERT = "${pkgs.coreutils}/bin/false";
    };
  };

  # Two of the module's hardening settings stop LibreOffice, which every
  # conversion to or from Office files runs. ProcSubset=pid hides
  # /proc/version and the like, and LibreOffice exits with "/proc not
  # mounted".
  #
  # Its system call filter also denies @chown, and LibreOffice chowns the
  # files of its profile, so the kernel kills it (exit code 159). The filter
  # is the module's, less @chown. The service still runs as its own dynamic
  # user with no capabilities, so it can only chown its own files.
  systemd.services.stirling-pdf.serviceConfig = {
    ProcSubset = lib.mkForce "all";
    SystemCallFilter = lib.mkForce [
      "~@cpu-emulation @debug @keyring @mount @obsolete @privileged @clock @setuid"
    ];
  };
}
