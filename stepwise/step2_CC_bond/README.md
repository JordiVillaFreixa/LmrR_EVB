# Step 2: C-C bond formation with 2-methylindole (leg 2, I -> adduct)

Mechanism (from the thesis scheme): 2.1 formation of the C-C sigma bond from indole pi-electrons (TS), 2.2 iminium-enamine tautomerization(s). Step 3 (hydrolysis) is not included.

Start structure: `structures/6i8n_complete.pdb` (copied from `D:\PhD_Thesis\LmrR_EVB\stepwise\structures\WT_LMRR_PAF\6i8n_complete.pdb`).

## QM charge source
`charges/fast_lmrr_5QM` (QM names -> step 2 meaning, to confirm):

| QM folder | Assumed meaning |
|---|---|
| RS2_1_to_TS2_1a | iminium + indole (2.1 reactant) -> TS (2.1) |
| TS2_1a_to_PS2_2 | TS -> product after tautomerization (2.2) |

## Status (29 Dec 2026)
- Stage 1 xTB geometries and charges exist (`xtb_preparation/RS2_1_to_TS2_1a`, `TS2_1a_to_PS2_2`).
- The ORCA PBE0/def2-SVP single points and HF/6-31G* RESP jobs have NOT been run (`evb_reference_summary/resp_charges.csv`).
- No OpenMM system, topology or parameters have been built yet.

## Planned cluster run (not started)
Same workflow as step 1 (see `../step1_iminium/README.md`).
