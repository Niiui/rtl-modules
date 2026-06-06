# RTL Archive

This repository is organized as a source archive for several RTL experiments, reusable blocks, and Vivado project collateral.

## Layout

- `src/modules/fts/`: signal reconstruction, zero-crossing, interpolation, and FFT-related HDL.
- `src/modules/`: reusable RTL blocks grouped by function, with their testbenches.
- `examples/magnitude_demo/`: standalone magnitude approximation demo.
- `projects/fir_da/project_1/`: Vivado project snapshot and generated IP/project outputs.
- `docs/RTL_CATALOG.md`: file-by-file index and short notes.

## How to browse

Start with `docs/RTL_CATALOG.md` for the classification of each file. The catalog keeps source RTL, testbenches, memory files, and generated Vivado outputs clearly separated.

## Archive policy

- Source RTL and testbenches stay close together for traceability.
- Example code is isolated from reusable blocks so the root stays clean.
- Vivado-generated outputs are kept only as a historical snapshot.
- Temporary simulator and editor files are filtered through `.gitignore`.

## Recommended upload shape

For a public GitHub archive, keep:

- source RTL
- testbenches
- small memory/init files
- waveform configuration files
- the catalog and README

If you later want a source-only repository, the `projects/fir_da/project_1/` subtree can be trimmed down to just source and test collateral.
