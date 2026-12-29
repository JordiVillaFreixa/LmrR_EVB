# Charge audit: charges/fast_lmrr_5QM (29 Dec 2026)

## Result
No charge set in the folder is validated for the step1/step2 OpenMM runs.
- **RESP charges (DFT/HF):** none computed. `evb_reference_summary/resp_charges.csv` says "vpot output file not found" for every state. The ORCA single points and HF/6-31G* RESP inputs exist but have not been run.
- **xTB charges:** available for several protocols, but none reproduces the Pinto barriers and some TS are not true saddle points.

Reference (Pinto, from `RUN_STEPS.md` in the MHETase repo): step 1 TS3 barrier 19.35 kcal/mol, reaction energy about +11.4 kcal/mol; step 2 TS4 barrier 1.86 kcal/mol, reaction energy about -21.8 kcal/mol.

## xTB protocols (stage 2/3, `xtb_preparation/stage2_five_xtb_protocols`)

| protocol | step 1 RS1_1 -> TS1_2 barrier (kcal/mol) | step 1 RS1_2b -> PS1_3 barrier / reaction (kcal/mol) | step 2 TS2_1a barrier / reaction (kcal/mol) | TS imaginary count (step 1 / step 2 TS) | charge coverage |
|---|---|---|---|---|---|
| GFN1_tight | -5.90 / -6.72 | not computed (TS and PS failed) | -2.46 / -21.59 | 0 / 0 | partial; several xTB failures |
| GFN2_tight | 1.13 / 2.20 | not computed | -3.79 / -17.38 | 1 / 1 | no RS1_2b, no RS2_1 |
| GFN2_normal | 1.11 / 2.20 | not computed | -4.07 / -17.63 | 1 / 1 | no RS1_2b, no RS2_1 |
| GFN2_etemp300 | 1.19 / 2.28 | not computed | -3.79 / -17.13 | 1 / 1 | RS1_2b TS only; no RS2_1 |
| GFN2_etemp500 | 0.05 / 2.21 | 13.42 / 11.50 | -3.83 / -17.18 | 0 / 1 | most complete |

Notes:
- A barrier below zero (GFN1_tight, step 2) means the "TS" lies below the reactant, so the endpoints are not connected through that TS.
- GFN2_etemp500 gives the closest value to the Pinto TS3 barrier and reaction energy (13.4 / 11.5 vs 19.4 / 11.4), but its RS1_2b -> PS1_3 TS has 0 imaginary frequencies, so it is not a verified saddle point.
- The base `xtb_preparation/` set has imaginary modes on the RS1_2b and PS1_3 minima (RS and PS imaginary count 1), so those geometries are not minima.

## Recommendation
1. Do not treat any xTB set as the final charge set.
2. Run ORCA (cluster) and RESP for the states listed in the METHODS reference (`charges/METHODS.json`: B3LYP-D3BJ/def2-SVP as reference). This is the only route to DFT-quality charges.
3. Until then, the GFN2_tight/GFN2_normal sets are the only ones with correct TS counts for both steps, but they lack RS1_2b and RS2_1 charges.
