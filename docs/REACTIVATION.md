# CSSDM Gradual Reactivation Runbook

This document describes the procedure for safely re-enabling the CSSDM stack on the
production CS:S/LinuxGSM server after the stack was disabled to stabilise the server.

---

## Background

A crash was reproduced at spawn time, reliably triggered by adding bots (`bot_add_t` /
`bot_add_ct`) immediately after a server restart with an empty player list.  The full
CSSDM stack was disabled as a short-term mitigation.  The upstream fix (alliedmodders/cssdm
PR #5 / commit c8de0aa) has been applied via PR #1 and merged into `main`.

---

## Prerequisites before re-enabling CSSDM

- [ ] Build pipeline passed — verify that the **Build and Package** GitHub Actions workflow
      completed successfully on the `main` branch after merging PR #1.
- [ ] A versioned release artifact has been downloaded and staged on the test server.
- [ ] The test server is running the same OS/kernel/srcds version as production.
- [ ] MetaMod:Source and SourceMod load cleanly without CSSDM active (`meta list`,
      `sm version`, `sm plugins list` all succeed with no errors).

---

## Go / No-Go criteria

Each layer below must pass **all** criteria before the next layer is enabled.

| Criterion | Check |
|---|---|
| No crash within 10 minutes of `bot_add_t` + `bot_add_ct` | Manual / watch LinuxGSM console log |
| No `FATAL` or `Exception` lines in `addons/sourcemod/logs/` | `grep -iE 'FATAL\|Exception' logs/*.log` |
| No `cssdm` extension error in `addons/sourcemod/logs/errors_*.log` | Manual review |
| Spawn and respawn cycle completes cleanly for ≥ 3 round transitions | Manual |
| No segfault/SIGSEGV in `css_crash_*.log` or LinuxGSM crash log | Manual |

---

## Activation order

Reactivate plugins one layer at a time.  Between each layer: run the go/no-go checklist
and observe the server for **at least 5 minutes** with bots active.

### Layer 0 — Extension only

Enable the CSSDM extension and verify it loads, with **no CSSDM plugins yet**.

```
# In cstrike/addons/sourcemod/configs/extensions.cfg
# Ensure the following line is present and uncommented:
"cssdm.ext.2.css.so"

# Then reload SM extensions:
rcon sm exts load cssdm
```

Expected: `meta list` shows cssdm extension loaded, no errors in SM logs.

---

### Layer 1 — Core (dm_basics)

Copy and enable only `dm_basics.smx`:

```
cp dist/addons/sourcemod/plugins/cssdm/dm_basics.smx \
   cstrike/addons/sourcemod/plugins/cssdm/dm_basics.smx
rcon sm plugins load cssdm/dm_basics
```

Regression test:

```
bot_add_t
bot_add_ct
# Observe server for 5 minutes — no crash
```

---

### Layer 2 — Equipment (dm_equipment)

```
cp dist/addons/sourcemod/plugins/cssdm/dm_equipment.smx \
   cstrike/addons/sourcemod/plugins/cssdm/dm_equipment.smx
rcon sm plugins load cssdm/dm_equipment
```

Regression test: verify weapon selection menu appears on spawn; watch for 3 round
transitions without a crash.

---

### Layer 3 — Spawn protection (dm_spawn_protection)

```
cp dist/addons/sourcemod/plugins/cssdm/dm_spawn_protection.smx \
   cstrike/addons/sourcemod/plugins/cssdm/dm_spawn_protection.smx
rcon sm plugins load cssdm/dm_spawn_protection
```

Regression test: confirm bots receive the colour-based spawn shield on respawn and that
it expires cleanly.  Observe for 5 minutes with bots active.

---

### Layer 4 — Preset spawns (dm_preset_spawns)

```
cp dist/addons/sourcemod/plugins/cssdm/dm_preset_spawns.smx \
   cstrike/addons/sourcemod/plugins/cssdm/dm_preset_spawns.smx
rcon sm plugins load cssdm/dm_preset_spawns
```

---

### Layer 5 — Bot quotas (dm_bot_quotas)

```
cp dist/addons/sourcemod/plugins/cssdm/dm_bot_quotas.smx \
   cstrike/addons/sourcemod/plugins/cssdm/dm_bot_quotas.smx
rcon sm plugins load cssdm/dm_bot_quotas
```

Final regression test: full stack active, run `bot_add_t` + `bot_add_ct` across multiple
map changes.  Pass all go/no-go criteria for ≥ 15 minutes.

---

## Rollback procedure

If a crash or go/no-go failure occurs at any layer, immediately roll back to the last
known-good state:

1. **Stop the server** (LinuxGSM `./cssserver stop`).
2. **Remove or disable the last-added plugin**:
   ```
   mv cstrike/addons/sourcemod/plugins/cssdm/dm_<last>.smx \
      cstrike/addons/sourcemod/plugins/cssdm/dm_<last>.smx.disabled
   ```
3. If the extension itself is suspect, disable it:
   ```
   mv cstrike/addons/sourcemod/extensions/cssdm.ext.2.css.so \
      cstrike/addons/sourcemod/extensions/cssdm.ext.2.css.so.disabled
   ```
4. **Restart the server** (`./cssserver start`).
5. **Confirm stability**: verify `meta list` and `sm plugins list` with no errors.
6. **Collect logs** before they rotate (see Log collection below).
7. Open an issue or update the PR with the crash details before attempting the layer again.

---

## Log collection

After any crash or unexpected error, capture the following before restarting:

```bash
# SourceMod error logs
cp -a cstrike/addons/sourcemod/logs/ ~/crash-logs-$(date +%Y%m%d%H%M%S)/

# LinuxGSM console log
cp ~/log/console/css-console.log ~/crash-logs-$(date +%Y%m%d%H%M%S)/

# Game crash dumps (if present)
ls -la cstrike/css_*.log 2>/dev/null
```

Key files to review:

| File | What to look for |
|---|---|
| `logs/errors_YYYYMMDD.log` | `FATAL`, `Exception`, `Native` errors |
| `logs/cssdm_*.log` or similar | Unusual plugin state transitions |
| `css-console.log` | Segfault, SIGSEGV, `Aborted` |
| `cssdm.cfg` diff | Unexpected convar changes |

---

## Final hardening (after stability is confirmed)

- Remove any `.smx.disabled` or `.so.disabled` stub files.
- Update `docs/SERVER_NOTES.md` with the confirmed active plugin set.
- Tag a production release in GitHub (`git tag vX.Y.Z && git push --tags`) so the
  **Build and Package** workflow produces a versioned artifact.
- Review and set `cssdm_spawn_protection` and `cssdm_prot_time` convars to appropriate
  values for the server (documented in `cfg/cssdm/cssdm.cfg`).
