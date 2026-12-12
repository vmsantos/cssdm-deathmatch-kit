# Installation

This package is based on the official CSSDM `v2.1.6-git326` Linux release, built
for SourceMod 1.13. It includes both the 32-bit extension and the 64-bit extension
under `addons/sourcemod/extensions/x64/`.

1. Back up the test server's `cstrike/` tree and configuration for rollback.
2. Stop the test server.
3. Copy the **contents** of `package/` into the server's `cstrike/` directory,
   preserving its directory structure. This installs both `addons/` and
   `cfg/cssdm/`; copying only `addons/sourcemod/` is not sufficient.
4. Preserve the existing LinuxGSM ownership and permissions.
5. Start the test server and verify `meta list`, `sm version`, `sm exts list`,
   and `sm plugins list`.
6. Confirm `dm_auto_teams.smx` and every CSSDM plugin loaded without errors.
   SourceMod selects the x86 or x86_64 CSSDM extension for the server architecture.
7. Check the console and SourceMod logs for gamedata/signature errors. If CSSDM
   reports that FFA could not be prepared, stop and do not proceed.

`cfg/cssdm/cssdm.cfg` is executed by CSSDM and enables FFA. `dm_auto_teams.smx`
assigns joining players to the smaller side, alternating T/CT on ties; a player
may still join Spectator. CS:S retains internal teams, while CSSDM FFA enables
damage and scoring against both teams.

Do not install this package on production until it passes `docs/RUNBOOK.md` on
a test server matching production's CS:S and MetaMod/SourceMod versions.
