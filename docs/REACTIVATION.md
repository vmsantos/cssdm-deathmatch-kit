# CSSDM FFA Reactivation

The previous runbook applied to an old, unvalidated package and is obsolete.
Use `docs/INSTALL.md` to install the current official CSSDM package on a test
server, then follow `docs/RUNBOOK.md` for functional checks and rollback.

The current package is based on upstream CSSDM `v2.1.6-git326`, includes
32-bit and 64-bit extensions, enables FFA, and adds automatic balanced team
assignment. It must pass the test-server runbook before any production deployment.
