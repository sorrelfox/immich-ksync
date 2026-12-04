# Changelog

## 1.0.1 — 2026-12-04

### Fixed

- **"Restore Files from Immich" now brings the files back on the next sync.** Restoring
  an album held by the safety gate forgot the held files, but nothing had changed on the
  server, so the next cycle skipped listing the album and the files only returned at the
  hourly rescan. Restoring now schedules a full listing of the album, and the request is
  stored, so restarting the app before the next sync keeps it.
- **A second network connection no longer inherits the first one's TLS settings.** A new
  connection could pick up an earlier connection's pooled connections, including one made
  without the configured client certificate.
- **The application icons are installed correctly.**

### Changed

- Tested against Immich 3.4 and the current Immich development branch.
- Packages for Debian 13, Ubuntu 26.04 LTS and 26.10 (Kubuntu) and Fedora 44 and 45 are attached
  to each release.
- Test runs no longer write to the user's own log, configuration or data.

## 1.0.0 — 2026-08-31

First release.
