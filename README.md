# CS:S Deathmatch Package

This repository stores the CS:S deathmatch plugin package that was prepared during the server setup work, along with install notes for the live CS:S/LinuxGSM server.

## What is included

- `package/` - the distributable CSSDM package tree
- `docs/INSTALL.md` - installation and verification steps
- `docs/SERVER_NOTES.md` - server-specific settings captured during the setup

## Quick install

Copy the contents of `package/` into your CS:S server `cstrike/` folder, then restart LinuxGSM and verify that SourceMod loads cleanly.

See `docs/INSTALL.md` for the exact steps.

## CI build

GitHub Actions compiles these plugin sources on every push, pull request, and manual trigger:

- `dm_basics.sp`
- `dm_bot_quotas.sp`
- `dm_equipment.sp`
- `dm_preset_spawns.sp`
- `dm_spawn_protection.sp`

Workflow file: `.github/workflows/build-cssdm-plugins.yml`

Artifacts published by each run:

- `cssdm-smx-<sha>`: compiled `.smx` files
- `cssdm-package-<sha>`: full packaged `cstrike` tree with compiled plugins under `addons/sourcemod/plugins/cssdm/`

## Auto deploy (GitHub Actions -> LinuxGSM)

The same workflow also supports automatic deploy to the server over SSH:

- Deploy runs automatically on push to the repository default branch.
- Deploy can also be run manually (`workflow_dispatch`).
- Manual runs can choose whether to restart LinuxGSM with `restart_server` (default: on).
- Manual runs can optionally enable backup with `run_backup` (default: off).
- Manual runs can optionally repair LinuxGSM wrapper with `repair_lgsm` (default: on).

Required repository **secrets**:

- `DEPLOY_SSH_HOST` (example: `css`)
- `DEPLOY_SSH_USER` (example: `ubuntu`)
- `DEPLOY_SSH_PORT` (example: `22`)
- `DEPLOY_SSH_PRIVATE_KEY` (private key content for SSH auth)

Optional repository/environment **variables**:

- `DEPLOY_CSTRIKE_PATH` (default: `/home/cssserver/serverfiles/cstrike`)
- `DEPLOY_BACKUP_DIR` (default: `/home/ubuntu/cssdm-backups`)
- `DEPLOY_RESTART_CMD` (default: `/home/cssserver/cssserver restart`)
- `DEPLOY_SERVICE_USER` (default: `cssserver`; user that should run LinuxGSM restart command)
- `DEPLOY_USE_SUDO` (default: `true`)
- `DEPLOY_RUN_BACKUP` (default: `false`; set `true` to run backup on push deploys)

Deploy behavior:

- Optionally creates a timestamped backup tarball of the live `cstrike` directory on remote host.
- Syncs the built package by uploading a tarball and extracting it on remote host (does not require remote `rsync`).
- Restarts server automatically on push deploys, and on manual runs when `restart_server=true`.
- If restart is unavailable, deploy attempts LinuxGSM stop/start, then live plugin reload via tmux session `cssserver`.
- If all restart/apply methods fail, workflow logs a warning and still completes deploy (files are synced; server apply remains manual).
- Backup/sync run with `sudo` by default (set `DEPLOY_USE_SUDO=false` only if remote user already owns all files/commands).
- Deploy uses SSH keepalive and retries backup automatically to reduce intermittent `Broken pipe` failures.
- When sudo is enabled, the workflow uses non-interactive sudo (`sudo -n`), so remote user must have passwordless sudo for required commands.
