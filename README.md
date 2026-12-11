# Marine Heat Waves - Matlab

Code for the paper *Global Impacts of Sea Surface Temperature Uncertainty on Marine Heatwave Characterization*.
(Uncertainty-Adjusted MHW; UA-MHW)

## Contents

| File                    | Description                                                                                                                                             |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Main_ReadMHW.m` | Main Script.                                                       |
| `detect_MHW.m`    | Code for MHW identification adapted from Zhao, Z., & Marin, M. (2019) https://github.com/ZijieZhaoMMHW/m_mhw1.0 |
| `mean_MHWmetrics.m`    | Compute mean MHW metrics |

## Data

SST data saved in Data/.

### CMEMS products

| Product                                                         | Use                      | Link                                                             |
| --------------------------------------------------------------- | ------------------------ | ---------------------------------------------------------------- |
| SST_GLO_SST_L4_REP_OBSERVATIONS_010_024 (ESA CCI, 1/20°)                | Main satellite SST product   | [doi.org/10.48670/moi-00169](https://doi.org/10.48670/moi-00169)  |

## Requirements

Matlab. Tested with versions 2022b and 2025b.

## Usage

1. Download all .m and the Data/ folder with a small dataset test.
2. Run `Main_ReadMHW.m`.

## Output

![Marine heatwave around Mallorca](MHW_Mallorca.jpg)
