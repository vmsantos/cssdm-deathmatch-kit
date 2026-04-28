# Install instructions

1. Stop the CS:S server.
2. Copy `package/addons/sourcemod/` into the server `cstrike/addons/sourcemod/` directory.
3. Keep the existing LinuxGSM ownership/permissions.
4. Restart the server.
5. In game or via RCON, verify:
   - `meta list`
   - `sm version`
   - `sm plugins list`
6. Confirm the CSSDM plugins are loaded and that the deathmatch flow works as expected.

## Notes

The package already contains the CS:S DM scripts, configuration files, and extension/plugin binaries from the build work.

## Re-enabling CSSDM after a server downtime

If the CSSDM stack was disabled for stability reasons, follow the layer-by-layer procedure
in `docs/REACTIVATION.md`.  That document includes the go/no-go checklist, rollback steps,
and log collection guide.
