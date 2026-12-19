# Adaptive multi-fidelity free-energy modeling: MATLAB reproduction files

MATLAB scripts, stored data, and reference artwork accompanying the manuscript
**Data-Driven Adaptive Multi-Fidelity Free Energy Modeling for Polymeric Phase Diagram Prediction**,
by Chang Liu, Zhijuan He, Qiuqi Li, and Kai Jiang.

The two systems are flexible AB diblock copolymers (`AB/`) and T-shaped
liquid-crystalline molecules (`T/`). The original figure-number directory structure is retained.

## Download and requirements

**Git LFS is required.** All `.mat` and `.fig` files are tracked with Git LFS.
After cloning, run these commands inside the repository:

```sh
git lfs install --local
git lfs pull
```

An ordinary source ZIP may contain LFS pointer files instead of the datasets;
check the download before running MATLAB. The working copy contains approximately 4 GB
of files, including repeated snapshots used by independent figure scripts.

The preparation environment uses **MATLAB R2024a on Windows**. Other releases and
operating systems have not been fully validated. MATLAB must be installed separately.
The following dependencies are already included:

| Dependency | Bundled location |
|---|---|
| UQLab 2.1.0 | `AB/UQLab_Rel2.1.0`, `T/UQLab_Rel2.1.0` |
| DACE | `AB/dace/dace`, `T/dace/dace`, and the existing Figure 5 copy |
| Sparse Grids Matlab Kit | `AB/Initial data/sparse-grids-matlab-kit-main` |
| S11 sparse-grid helpers | `T/Figure_S11/gPC和MFK的消融实验/sparse_grid_tools` |

Entry scripts initialize their local toolboxes. The separate Python and MATLAB archive
checking tools are not needed to run the AB/T workflows and are not included in this
minimal package.

## Run the main workflows

Start each workflow in a fresh MATLAB session. From the repository root:

```matlab
cd(fullfile('AB','Amfk_AB'))
SUM_main0405
```

For the T system, start again from the repository root:

```matlab
cd(fullfile('T','AMFK_T'))
SUM_mainT0415
```

These workflows rebuild the surrogate updates from the supplied energy datasets.
They do not launch a new SCFT solver. The T workflow also applies the archived local
energy-comparison correction; see the data notes below for its remaining gaps and
inference rules.

**Do not recursively add the entire repository to the MATLAB path.** Several figure
folders deliberately contain different implementations with the same function name.
Change to the indicated entry folder and run its entry point. The additional scripts
directly under `AB/` are retained historical variants; use `AB/Amfk_AB/` for the
documented manuscript workflow.

## Figure entry points

Paths below are relative to the repository root. Change to the entry file's directory
before running it, and keep all adjacent data folders intact.

| Figure | Main entry |
|---|---|
| 2 | `AB/Figure_2/main_Figure_2.m` |
| 4a | `AB/Figure_4a/main_Figure_4a.m` |
| 5 | `AB/Figure_5/main_Figure_5.m` |
| S2 | `AB/Figure_S2/main_Figure_S2.m` |
| S3 | `AB/Figure_S3/main_Figure_S3.m` |
| S4 | `AB/Figure_S4/main_Figure_S4.m` |
| S5 | `AB/Figure_S5/main_Figure_S5.m` |
| 3 | `T/Figure_3/main_Figure_3.m` |
| 4b | `T/Figure_4b/main_Figure_4b.m` |
| S7 | `T/Figure_S7/main_Figure_S7.m` |
| S8 | `T/Figure_S8/main_Figure_S8.m` |
| S9 | `T/Figure_S9/main_Figure_S9.m` |
| S10 | `T/Figure_S10/main_Figure_S10.m` |
| S11 | `T/Figure_S11/main_Figure_S11.m` |
| S12 | `T/Figure_S12/main_Figure_S12.m` |

Run the `main_Figure_*.m` file in the figure-number folder. It calls the
existing routines and gathers the final panels in `Result_Figure_*` beside
the entry; S12 retains its existing `Result_S12` name. Original routines may
also write their own output subfolders. Each main entry restores the previous
working directory and MATLAB path when it finishes or errors.

For example, from the repository root:

```matlab
run_folder = fullfile(pwd, 'AB', 'Figure_5');
cd(run_folder)
main_Figure_5
```

Figure 5 and S11 fit models and can take longer than the saved-result plots.
S8 calls the existing Step0--Step4 wrappers (all nine phase indices for
steps 0--3, indices 1 and 9 for step 4). S9 calls the existing wrappers for
indices 2, 3, 4 and 8; their original stopping rules are retained.

The change-rate entries are `AB/Indicator/main_AB_Indicator.m` and
`T/Indicator/main_T_Indicator.m`; each returns a results table and saves
CSV/MAT copies in its `Result_Indicator` subfolder.

Previously exported PNG/FIG/PDF results have been removed from the upload
copy; rerunning the entries recreates the individual panels. Legacy SVG files
and their layout folders were also removed; the main entries do not require
them. Figures S1 and S6 contain only reference structure
artwork, with no identified MATLAB renderer, so their PDFs are retained.
Molecular schematics and manual publication-page layouts are not regenerated
by the numerical entries. Toolboxes, data folders, `AB/Amfk_AB` and `T/AMFK_T`
are not changed by this figure-output cleanup.

## Data and reproduction notes

The supplied MAT/DAT data and numerical parameters are retained. Some plotting scripts
apply display smoothing, masks, or local color adjustments. These operations and publication-page
layout should be distinguished from raw model predictions. Hiding the initial boundary
markers in some sampling plots does not remove the corresponding stored training records.

The T correction identifies 23 phase-41 background positions and requests 34 additional
phase-specific energy records after accounting for existing training data. The supplied
database contains 32 of those records; both phase energies at `(chi,f_B)=(0.29,0.37)` are
missing. The current code uses available paired energies and local-label inference,
with a region split at chi=0.25; missing energy values remain NaN. This is not a new,
complete run of 34 SCFT calculations. Existing energy rounding behavior is preserved.

Figure S12 uses three distinct snapshots: `TSUM0912_4.mat`, `SUM1127_97.mat`, and
`SUM1116.mat`. In `SUM1116.mat`, rows 18–23 contain 312 added phase-coordinate records
(156 for each of phases 4 and 41), corresponding to 268 distinct parameter positions
across phases. Those rows are local update batches, not global iteration numbers.
Training records, unique positions, and attempted SCFT calls are different counts;
the archive does not establish every historical attempted-call total.

The current Figure 5(d) entry specifies a global Maximin selection of `num_train=50`;
phase-existence filtering can reduce usable per-phase counts. The initial T sampling
display contains 13 sparse and 24 additional boundary positions.

The new entries passed MATLAB syntax checks. Actual execution verified AB figures
2, 4(a), S2-S5; T figures 4(b) and S10; both indicator entries; and representative
S8/S9 sampling panels, including output files and working-directory restoration.
Figure 5 and S11 model fitting and every remaining panel were not rerun during
this packaging change. No new SCFT calculations were launched.

## Licensing and third-party components

At the repository owner's request, no new license has been selected for project-authored
code. This README does not grant additional reuse or redistribution rights. Third-party
components retain their existing licenses and notices:

- **UQLab**: copyright (c) 2018–2024 Stefano Marelli and Bruno Sudret (ETH Zurich).
  See [AB license](AB/UQLab_Rel2.1.0/LICENSE) and [T license](T/UQLab_Rel2.1.0/LICENSE)
  for the complete three-clause redistribution terms and disclaimer.
- **Sparse Grids Matlab Kit**: copyright (c) 2009–2023 L. Tamellini, F. Nobile,
  C. Piazzola. The original `LICENSE.txt` is retained in its bundled directory and
  in the S11 sparse-grid helper directory.
- **DACE**: the bundled `Contents.m` identifies copyright (c) 2002 Hans Bruun Nielsen
  and IMM. The original source headers and `dace.pdf` are retained; no replacement
  license for this component is asserted.

Dependencies are included for reproducibility. Their authors and institutions do not
endorse this manuscript or the packaging changes. MATLAB itself is not redistributed.
