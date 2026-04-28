# CS:S Deathmatch Package

This repository stores the CS:S deathmatch plugin package that was prepared during the server setup work, along with install notes for the live CS:S/LinuxGSM server.

## What is included

- `package/` - the distributable CSSDM package tree
- `docs/INSTALL.md` - installation and verification steps
- `docs/SERVER_NOTES.md` - server-specific settings captured during the setup
- `docs/RUNBOOK.md` - operational runbook (current state, re-enable order, spawn regression test)
- `docs/REACTIVATION.md` - gradual reactivation runbook (rollback, go/no-go criteria, log collection)
- `.github/workflows/build.yml` - CI workflow that compiles plugins and packages releases

## Quick install

Copy the contents of `package/` into your CS:S server `cstrike/` folder, then restart LinuxGSM and verify that SourceMod loads cleanly.

See `docs/INSTALL.md` for the exact steps.
