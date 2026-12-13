# Bubblewrap Containment Script — Customization Notes (SPECIFICATION ONLY)

**Evidence Tier:** SPECIFICATION  
**Date:** 2026-12-12  
**Status:** Non-operational. Not integrated with TrustOS runtime.

## Target Assumptions (until specified)
- Linux distribution: Debian / Ubuntu (or derivative) — common base for unprivileged user namespaces.
- Python runtime: Python 3.10+ (system or venv).
- Bubblewrap package: `bubblewrap` (apt install bubblewrap).

## Portable Flags Already Used
- `--unshare-all`, `--die-with-parent`, `--new-session`, `--clearenv`
- Minimal `--ro-bind` / `--ro-bind-try` for `/usr`, `/bin`, `/lib`, `/lib64`
- Explicit writable output directory only

## Common Customizations
- **Debian/Ubuntu**: Ensure `kernel.unprivileged_userns_clone=1` and AppArmor permits unprivileged namespaces if restricted.
- **Python path**: Adjust `/usr/bin/python3` if using a venv (`--ro-bind` the venv and set `PATH`).
- **Seccomp**: Optional. Generate a BPF filter separately and pass via `--seccomp` if required; namespace isolation is the baseline.
- **Additional mounts**: Add only what the inference entrypoint needs (e.g., a specific shared library). Prefer read-only.

## Local Dry-Run
Running the script with fewer than 3 arguments prints usage and exits 0 (fail-closed default).

No kernel changes. Human-gated for any further adaptation.
