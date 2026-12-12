# CSSDM FFA Test Runbook

Do not use the test package on production until every stage passes on a test
server matching production's CS:S, OS, architecture, MetaMod, and SourceMod.

## Preconditions

- Keep a backup of the current `cstrike/` tree and server configuration.
- Start with MetaMod and SourceMod only; verify `meta list` and `sm version`.
- Install the package as described in `INSTALL.md`.
- Verify `sm exts list` shows CSSDM loaded and `sm plugins list` shows the five
  upstream plugins plus `dm_auto_teams.smx`.
- Check logs for missing signatures, gamedata failures, and plugin errors.

If FFA gamedata is unavailable or fails to prepare, stop here; a loaded CSSDM
extension alone does not mean FFA is active.

## Functional stages

1. **Connection/team assignment:** connect multiple clients. They should enter
   T/CT automatically, balanced across the smaller side; ties should alternate.
   Joining Spectator and rejoining should also work.
2. **FFA damage and score:** have T shoot T, CT shoot CT, and each side shoot
   the other. Every hit should deal normal damage and every kill should score.
3. **Spawn and respawn:** test preset random spawns and repeated deaths on each
   supported map. Verify players do not repeatedly spawn within 600 units of
   another player when another preset is available.
4. **Weapons:** verify the equipment menu appears on spawn, each selected weapon
   is equipped, and `buy`, `autobuy`, `rebuy`, and `buyequip` do not invoke the
   standard buy flow.
5. **Stability:** repeat with bots, empty-server startup, map changes, and at
   least 15 minutes of play. Watch the server console and SourceMod logs.

Record the map, client/bot counts, chosen teams, weapon choices, and logs for
each failed test. Do not infer success from the package build alone.

## Go/no-go

Proceed only if all functional stages pass, there are no crashes or SourceMod
errors, CSSDM FFA gamedata loaded successfully, and team damage/score behavior
is confirmed for same-team and opposing-team players.

## Rollback

If the server crashes or any stage fails:

1. Stop the test server.
2. Restore the backed-up `cstrike/` tree and configuration.
3. Start the server and verify MetaMod/SourceMod without CSSDM.
4. Preserve console and SourceMod logs before another attempt.

Production deployment is a separate, explicit step after test results are reviewed.
