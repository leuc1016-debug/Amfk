# Adaptive multi-fidelity free-energy modeling: MATLAB reproduction files

MATLAB scripts, stored data, and reference artwork accompanying the manuscript **Data-Driven Adaptive Multi-Fidelity Free Energy Modeling for Polymeric Phase Diagram Prediction**.

The two systems are flexible AB diblock copolymers (`AB/`) and T-shaped liquid-crystalline molecules (`T/`). The original figure-number directory structure is retained.

## Download and requirements

Use **Git LFS** when cloning this repository to download the complete `.mat` and `.fig` files. If you already have the full code and datasets locally, you can run the MATLAB scripts directly.

After cloning, run these commands inside the repository:

```sh
git lfs install --local
git lfs pull
```

The preparation environment uses **MATLAB R2024a on Windows**. Other releases and operating systems have not been fully validated. MATLAB must be installed separately.

The following dependencies are already included:

| Dependency | Bundled location |
|---|---|
| UQLab 2.1.0 | `AB/UQLab_Rel2.1.0`, `T/UQLab_Rel2.1.0` |
| DACE | `AB/dace/dace`, `T/dace/dace`, and the existing Figure 5 copy |
| Sparse Grids Matlab Kit | `AB/Initial data/sparse-grids-matlab-kit-main` |
| S11 sparse-grid helpers | `T/Figure_S11/gPC和MFK的消融实验/sparse_grid_tools` |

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

**Do not recursively add the entire repository to the MATLAB path.** Several figure folders deliberately contain different implementations with the same function name. Change to the indicated entry folder and run its entry point.

The additional scripts directly under `AB/` are retained historical variants; use `AB/Amfk_AB/` for the documented manuscript workflow.

## Figure entry points

Paths below are relative to the repository root. Change to the entry file's directory before running it, and keep all adjacent data folders intact.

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

The change-rate entries are `AB/Indicator/main_AB_Indicator.m` and `T/Indicator/main_T_Indicator.m`.

## Licensing and third-party components

At the repository owner's request, no new license has been selected for project-authored code. This README does not grant additional reuse or redistribution rights. Third-party components retain their existing licenses and notices:

- **UQLab**: copyright (c) 2018–2024 Stefano Marelli and Bruno Sudret (ETH Zurich). See [AB license](AB/UQLab_Rel2.1.0/LICENSE) and [T license](T/UQLab_Rel2.1.0/LICENSE) for the complete three-clause redistribution terms and disclaimer.
- **Sparse Grids Matlab Kit**: copyright (c) 2009–2023 L. Tamellini, F. Nobile, C. Piazzola. The original `LICENSE.txt` is retained in its bundled directory and in the S11 sparse-grid helper directory.
- **DACE**: the bundled `Contents.m` identifies copyright (c) 2002 Hans Bruun Nielsen and IMM. The original source headers and `dace.pdf` are retained; no replacement license for this component is asserted.

Dependencies are included for reproducibility. Their authors and institutions do not endorse this manuscript or the packaging changes. MATLAB itself is not redistributed.
