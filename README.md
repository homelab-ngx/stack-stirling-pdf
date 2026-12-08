# stack-stirling-pdf

[Stirling-PDF](https://www.stirlingpdf.com), a web app that merges, splits,
converts, compresses and OCRs PDF files, as a stack for
[homelab-ngx](https://github.com/homelab-ngx/homelab-ngx). It is built from
nixpkgs and has no database.

## Getting started

1. Add the stack: `homelab stacks add github:homelab-ngx/stack-stirling-pdf`,
   or Add stack on the dashboard's Stacks page.
2. Approve the grants and start the stack.
3. Open `https://pdf.<your domain>`.

The stack's system is about 6 GB on disk, most of it LibreOffice,
Tesseract and Java, all from the NixOS binary cache. Stirling-PDF starts in
about 10 seconds and uses about 650 MB of memory when idle.

## What works

Tested on a running stack: merge, compress, OCR (Tesseract, every language
nixpkgs ships), PDF to image, PDF to Word, and Word or text files to PDF.
Conversions to and from Office files run LibreOffice.

These are turned off, because nixpkgs lacks the tool they need:

- PDF to EPUB and other e-book formats (Calibre is left out to keep the
  stack smaller);
- PDF to CBR (`rar`);
- the ImageMagick step of Compress. Compress still works without it.

## No login

The stack runs `stirling-pdf-free`, the MIT-licensed part of Stirling-PDF.
It has no login page and no user accounts, so anyone who can open
`pdf.<your domain>` can use it.

Stirling-PDF's login, and its sign-in through an OpenID Connect provider,
are in its proprietary module. nixpkgs builds that module only in the
`stirling-pdf` package, which has an unfree license and is not in the NixOS
binary cache, so every host would compile it from source. This stack does
not use it.

## Files and backup

Uploaded files go to temporary folders, which Stirling-PDF clears within 24
hours. `/var/lib/private/stirling-pdf` in the stack holds a generated
settings file, logs and example pipelines. Stirling-PDF writes them again
when the folder is empty, so the stack recommends no folders for backup.

Settings are environment variables. To change one, set it on the stack and
restart `stirling-pdf.service`, for example:

```bash
echo de-DE | homelab stacks var set stirling-pdf SYSTEM_DEFAULTLOCALE --value-stdin
```

The names are in Stirling-PDF's
[configuration docs](https://docs.stirlingpdf.com/Configuration/).

<!-- manifest:start -->
<!-- Made from homelab-stack.json. Change the manifest, not these lines. -->

Stirling-PDF web app for editing, converting and OCRing PDF files.

## Services

- [Stirling-PDF](https://www.stirlingpdf.com) (`stirling-pdf.service`): Self-hosted web app for editing, merging, splitting, converting and OCRing PDFs.

## Grants

You approve each of these before the stack starts.

- Route: `pdf.<your domain>` to port 8080 in the stack, with requests up to 2000MB.

## Health

An update is kept when all of this holds, and rolled back when it does not.

- `stirling-pdf.service` is active.
- Port 8080 answers at `/api/v1/info/status`.

Manifest version 1.1, built with nixpkgs `nixos-unstable`. Runs on [homelab-ngx](https://github.com/homelab-ngx/homelab-ngx).

<!-- manifest:end -->

## License

MIT, see [LICENSE](LICENSE). Stirling-PDF itself is MIT licensed in the
build this stack uses.
