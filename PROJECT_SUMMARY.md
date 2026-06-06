# Project Summary

This repository was reorganized to separate source RTL, example demos, and Vivado project artifacts for a clean GitHub archive.

## What I changed

- Moved reusable modules and testbenches into `src/`.
- Moved the magnitude demo into `examples/magnitude_demo/`.
- The Vivado project snapshot from `projects/fir_da/project_1` has been cleaned:
  - Source imports from `project_1.srcs/sources_1/imports/` were copied to `projects/fir_da/src/`.
  - IP files under `project_1.ip_user_files/ip/` were copied to `projects/fir_da/ip/`.
  - All generated/tool-managed files (synthesis runs, caches, simulation outputs, project workspace files, journals, logs, binary nets) were moved to `projects/fir_da/generated_backup/` to keep the project lightweight while preserving the original outputs in a single backup location.

## Files kept in-place

- Source RTL and testbenches (copied to `projects/fir_da/src/` and `src/modules/`).
- IP user files (copied to `projects/fir_da/ip/`).
- Documentation `docs/RTL_CATALOG.md` and `README.md` updated to reflect layout.

## How to revert or inspect removed artifacts

All removed/generated artifacts were not deleted but moved to `projects/fir_da/generated_backup/`.

## Next steps you may want

- Remove `projects/fir_da/generated_backup/` if you are sure you don't need the Vivado outputs anymore.
- Initialize a git repo and commit to create a clean history for upload to GitHub.
- Optionally split `projects/fir_da/src/` into more granular subfolders if desired.
