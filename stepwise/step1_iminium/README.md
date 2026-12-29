# Step 1: iminium ion formation (leg 1, R -> I)

Mechanism (from the thesis scheme): 1.1 nucleophilic attack of the pAF amine on the aldehyde carbonyl carbon, 1.2 proton redistribution (TS), 1.3 elimination of water to the iminium ion. Step 3 (hydrolysis) is not included.

Start structure: `structures/6i8n_complete.pdb` (copied from `D:\PhD_Thesis\LmrR_EVB\stepwise\structures\WT_LMRR_PAF\6i8n_complete.pdb`).

## QM charge source
`charges/fast_lmrr_5QM` (QM names -> step 1 meaning, to confirm):

| QM folder | Assumed meaning |
|---|---|
| RS1_1_to_TS1_2 | reactant (1.1) -> TS (1.2) |
| TS1_2_to_PS1_2b | TS -> intermediate (1.2b) |
| RS1_2b_to_PS1_3 | intermediate -> iminium (1.3) |

## Status (29 Dec 2026)
- Stage 1 xTB geometries and charges exist (`xtb_preparation/RS1_1_to_TS1_2`, `TS1_2_to_PS1_2b`, `RS1_2b_to_PS1_3`).
- The ORCA PBE0/def2-SVP single points and the HF/6-31G* RESP jobs have NOT been run (`evb_reference_summary/resp_charges.csv`: "vpot output file not found"). So there are no DFT-quality RESP charges yet.
- No OpenMM system, topology or parameters have been built yet.

## Planned cluster run (not started)
1. ORCA single points and RESP jobs (`single_point_qm/`, cluster).
2. RESP charges -> lab force-field parameters for R, TS and I.
3. Build R and I OpenMM systems (spherical boundary, following the MHETase `scripts/droplet` approach).
4. Equilibration, mapping-FEP sampling, analysis.
