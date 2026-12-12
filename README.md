# CS:S Deathmatch FFA Package

This repository packages the official CSSDM 2.1.6-git326 release for SourceMod 1.13,
plus automatic T/CT balancing for a free-for-all server. CSSDM FFA lets players
damage and score against everyone regardless of their internal CS:S team.

## Contents

- `package/` - official CSSDM binaries, gamedata, maps, and configuration, including x86 and x86_64 extensions
- `package/addons/sourcemod/scripting/dm_auto_teams.sp` - assigns players to the smaller team, alternating on ties
- `docs/INSTALL.md` - installation and verification steps
- `docs/RUNBOOK.md` - staged FFA validation and rollback procedure
- `.github/workflows/build.yml` - compiles SourcePawn plugins, checks both extension architectures, and packages releases

## Quick install

Copy the contents of `package/` into a CS:S test server's `cstrike/` directory.
Do not replace a production installation before the staged procedure in
`docs/RUNBOOK.md` passes.

The upstream binaries are from the official
[CSSDM v2.1.6-git326 release](https://github.com/alliedmodders/cssdm/releases/tag/v2.1.6-git326).
