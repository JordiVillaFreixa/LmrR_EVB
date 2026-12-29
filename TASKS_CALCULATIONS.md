# LmrR_EVB — computational tasks required for publication

Companion to `../Article_LmrR_Paper/TASKS_TO_PUBLICATION.md`. Item numbers
here (**EVB-n**) are the ones that file cross-references.

**The problem in one sentence:** the 21 EVB barriers in manuscript Table 1
exist in this repository only as a hard-coded Python literal in
[`concerted/analysis/dotplot.py`](concerted/analysis/dotplot.py), with no
`qfep` output, no free-energy profile and no energy file behind any of them.

---

## Phase A — Recover the production data (BLOCKER)

### EVB-1 · Retrieve the cluster output

Everything else waits on this.

`prep_scripts/fep.sh` wrote to `/home/hp/results/LMRR/<MUTANT>/`, one
directory per variant, each containing `relax_012.re`, `replica*/` and the
`qdyn`/`qfep` output. None of it is here.

- [ ] Locate the machine (`/home/hp/nayanika/…` — Nayanika's workstation or
      the group cluster). **Do this first and with some urgency**: if that
      disk is wiped, the entire campaign must be rerun.
- [ ] Copy back, per variant: `*.top`, `*.fep`, `relax_*.inp/.log`,
      `replica*/fep_*.en`, `replica*/*.log`, and every `qfep` output.
- [ ] Archive under `concerted/results/<MUTANT>/`. Energy files are large —
      keep the `.en` out of git (`.gitignore` already blocks them) and put
      them in the Zenodo deposit instead. The `qfep` outputs are small and
      **must** be committed: they are the evidence for Table 1.
- [ ] Re-derive all 21 barriers from the recovered output and diff against
      `dotplot.py`. Any value that cannot be reproduced gets recomputed or
      withdrawn.

### EVB-2 · The three variants that do not add up

| Variant | Problem |
|---|---|
| `ALA11L` | `structures/mutations/solvation_summary.txt`: **"Skipped A11L and A91E mutations (incomplete sidechains)"** — no solvated structure exists, yet Table 1 reports 18.125, the lowest barrier in the paper, cited in the abstract |
| `ALA91E` (A92E) | Same skip; Table 1 reports 19.349 |
| `ASN14A` | Structure prepared and solvated, but **no barrier anywhere in this repository**. The manuscript's 20.801 is untraceable. Note it equals WT + 0.001 — a placeholder shape |
| `ASN19A` | Barrier 21.329 present in `dotplot.py`, but **no structure was ever prepared**, and the manuscript drops the value silently |

- [ ] Rebuild `A11L` and `A92E` properly. These are not alanine
      substitutions — one adds a leucine, one adds a glutamate — so PyMOL
      must build a full side chain and the rotamer must be relaxed. That is
      presumably why they were skipped.
- [ ] Run `ASN14A` (structure is ready) and obtain a real barrier.
- [ ] Decide `ASN19A`: prepare the structure and run it, or withdraw it. It
      cannot stay as a number with no model.
- [ ] Reconcile with the mapping fix (Phase B) — `ASN19A` vs `ASN18A` is
      entangled with the `L18A`/`N19A` confusion.

### EVB-3 · Fix the reactive-region charges (BLOCKER)

No `.fep` file in this repository carries an integer total charge in both
states, which it must:

| File | Atoms | Σq state 1 | Σq state 2 | Δ |
|---|---|---|---|---|
| `LMRR_WT.fep` = `LMRR_WT2.fep` = `fixed.fep` = `LMRR_WT_fixed.fep` | 61 | +1.0009 | −0.0041 | −1.005 |
| `LMRR_WT3.fep` | 59 | +1.3550 | +1.3550 | 0.000 |
| `LMRR_WT4.fep` | 60 | +1.4700 | +1.4150 | −0.055 |

Manuscript SI Table S3 transcribes a 60-atom set summing to **+0.5786 /
+0.6645**, matching none of them.

- [ ] Establish the intended chemistry. The iminium is +1 and 2-methylindole
      neutral, so the reactant state should be **+1**. Whether the product is
      +1 (zwitterionic adduct) or 0 (indolium proton released to the `ho2`
      water) determines whether a charge change is physical. Decide it, write
      it down, and make the `.fep` match.
- [ ] Rebuild the charge sets so each state sums to its integer. A
      non-integer total is not a rounding artefact; it is an error.
- [ ] If the charges change, **every barrier must be recomputed.**
- [ ] Regenerate SI Table S3 from the corrected file instead of transcribing.
- [ ] Resolve the repeated atom labels flagged in the author review notes
      (`imi.C2`, `imi.C4`, `imi.H10` each appear twice in S3) by using
      topology indices, not names.

### EVB-4 · Complete and document the EVB parameters (BLOCKER)

The committed FEP files are unfinished templates:

- `LMRR_WT2.fep` has a literal **`<FIX>`** where the H₁₂ off-diagonal
  coupling belongs, and an **empty `[bond_types]` section** — no Morse
  parameters at all.
- `LMRR_WT_fixed.fep` / `fixed.fep` have `off_diagonals = 1 2 2 12 0 0`,
  i.e. **A_ij = 0 and μ_ij = 0** — no coupling.

So the files here cannot be what produced the barriers.

- [ ] Recover the actual H₁₂ (A_ij, μ_ij) and the state-energy shift (α) used
      in production, and commit the real `.fep`.
- [ ] **Fix Morse entry 10.** In `LMRR_WT3.fep`/`LMRR_WT4.fep`,
      `prd.C10–prd.O3` is given *D* = 106 kcal mol⁻¹, α = 1.8 Å⁻¹,
      *r*₀ = **1.09 Å** — C–H parameters on a C–O bond (*r*₀ ≈ 1.43 Å).
      Copy-paste error; check every other entry the same way.
- [ ] Reconcile the atom naming. `input/fep/FC_step2.qmap` uses
      `IMI.C2`/`MID.C3`/`INT.*`, while the `.fep` files and the `.lib` files
      use `imi.C10`/`paf.*`/`ho2.*`/`prd.*`. These name two different
      models. Establish which qmap generated the production FEP.
- [ ] Record the Q and Qtools versions (headers say Qtools 0.7.0).
- [ ] Record temperature, timestep, equilibration and production length per
      window, restraints, thermostat, protonation states and seeds.
      **Do not substitute the GPX6 protocol** because `README.md` calls this
      "an extension of the GPX6 EVB model" — verify it was actually used.

### EVB-5 · Use the replicas you already ran

`prep_scripts/fep.sh` runs `q_genfeps.py … --repeats 5 --frames 51`.

**Five replicas per variant were generated.** The manuscript states that only
one profile exists per variant and that no uncertainty can be estimated. That
is very likely wrong, and fixing it strengthens the paper more than anything
else on this list.

- [ ] Map all 5 replicas per variant with `q_mapper.py`.
- [ ] Report mean ± SEM per variant; propagate into ΔΔG‡.
- [ ] Run `q_analysefeps.py` for convergence: per-replica spread, forward
      vs reverse hysteresis, drift across windows.
- [ ] Flag non-overlapping windows and rerun those variants if needed.
- [ ] Hand the SEMs to the manuscript — Table 1, Figure 2 error bars, and the
      correlation confidence intervals all change.

### EVB-6 · Decide which differences survive

Once SEMs exist, most of the paper's fine structure is testable:

- [ ] Test each ΔΔG‡ against WT. Differences of 0.3–0.6 kcal mol⁻¹
      (L9A +0.327, S97A +0.530, I16A +0.585) are near typical EVB replicate
      spread and may well vanish.
- [ ] Report barriers to **two decimals**. Three decimals (18.328 vs 18.330)
      claim a precision no EVB profile has.
- [ ] Re-examine whether `F93A` (+1.529) and the low-barrier group
      (`A11L`, `L18A`, `N88A`, `S95A`, ≈ −2.5) remain separated.

---

## Phase B — Fix the residue mapping (BLOCKER)

Three mappings are in circulation and they disagree:

| Experimental | Manuscript SI S1 | `latex_from_thesis` CSV | `dotplot.py` |
|---|---|---|---|
| L18A | `LEU17A` → 18.328 | `ASN18A` → 19.385 | `ASN18A` ← **a leucine mapped onto an asparagine** |
| N19A | `ASN18A` → 19.385 | `ASN19A` → 21.329 | `ASN19A` |

The choice moves the headline correlation from **−0.408** to **−0.320**.

### EVB-7 · Derive the mapping from the structures

- [ ] Script a pass over the 18 files in `structures/mutations/`: read each
      PDB, find the residue that differs from WT, report position and
      identity. The filename is a claim; the coordinates are the evidence.
- [ ] Cross-check against the `6I8N` sequence and the stated offset rule
      (pAF outside the polypeptide ⇒ simulation numbering one lower above
      position 15).
- [ ] Emit one canonical `mapping.csv` (experimental label, simulation label,
      simulation residue index, WT residue, mutant residue) and make it the
      only mapping any script reads.
- [ ] Fix `standardize_variant` in `dotplot.py` — `'L18A': 'ASN18A'` is wrong
      on its face.
- [ ] Re-emit `../Article_LmrR_Paper/LmrR_matched_data.csv` from it.

---

## Phase C — QM reference data (DECISION REQUIRED)

**Recommendation: exclude QM from this paper.** The audit of `charges/` and
`QM/` found:

- one converged DFT SCF (`QM/vlx_20260731_35fc9548.h5`, B3LYP/def2-SVP,
  −1243.961681 Ha) on an **unoptimised** geometry;
- every hybrid-functional job input-only — the notebooks record
  `ORCA was NOT found`, `RUN_ORCA=False`; all 90 rows of
  `qm_reference_for_evb/qm_benchmark_energy_summary.csv` empty;
- **no verified transition state** — the `*_TS.pdb` files carry
  `REMARK 14 … NOT VERIFIED SADDLE POINTS`; in the primary xTB set every TS
  has *zero* imaginary frequencies, and stage-2's "one imaginary" cases are
  −5 to −13 cm⁻¹, i.e. noise. No IRC anywhere;
- **no RESP charges for any EVB fragment** (`imi`, `ind`, `paf`, `ho2`,
  `prd`); `resp_charges.csv` is `False` in all 15 rows;
- only GFN1/GFN2-xTB energetics are complete, and those "TS" structures were
  minimised, not saddle-point searched, so they are not barriers.

### EVB-8 · If excluding (recommended, ~1 day)

- [ ] Keep the Methods sentence stating charges came from
      Maestro/`ffld_server`. It is accurate.
- [ ] Add one Discussion sentence naming DFT/RESP charges as planned work.
- [ ] Move `charges/` to a clearly-labelled exploratory branch or subfolder
      so no reader mistakes it for paper data.

### EVB-9 · Clean up regardless (~2 days)

- [ ] Delete `charges/Reaction_QM_Barriers_Modes_Charges.ipynb` — **invalid
      JSON**, will not open.
- [ ] Remove the 4 `.bak_*` files, `Optimize_b3lyp copy.ipynb`,
      `Optimize_b3lyp (2).ipynb`, `.ipynb_checkpoints/`, and the duplicated
      `01`–`06` prepare scripts (each exists as both `.py` and `.ipynb`).
- [ ] Pick one authoritative notebook per task and say so in
      `charges/README.md`; 27 notebooks with no index is unusable.
- [ ] Deduplicate the 18 `step_*.pdb`, byte-identical between `charges/` and
      `QM/`.
- [ ] Replace absolute Windows paths (`D:\PhD_Thesis\…`, `C:\Users\…`) with
      relative ones.
- [ ] Clear notebook outputs before committing.

### EVB-10 · If including QM instead (~1 month, then a full EVB rerun)

- [ ] **First**, review the cluster models: step-1 clusters are neutral
      overall but contain gas-phase ion pairs likely to collapse on
      optimisation. Fix the models before spending DFT time.
- [ ] Optimise RS and PS at a stated level (B3LYP-D3BJ/def2-TZVP or similar).
- [ ] Genuine saddle-point searches: scan → `OptTS` → verify **exactly one**
      imaginary mode along the intended coordinate → **IRC** to confirm it
      connects the right minima.
- [ ] Frequencies and ZPE at the same level; treat 2.2a and 2.2b separately
      (currently merged).
- [ ] RESP per FEP fragment at a stated level with proper atom equivalencing,
      mapped onto the `.lib` files.
- [ ] **Rerun the entire EVB campaign** with the new charges.
- [ ] Install ORCA, or drop the ORCA-dependent notebooks entirely.

---

## Phase D — Repository hygiene (for the data deposit)

### EVB-11 · Git history

`charges/.conda` — a 230 MB Linux conda environment, 8949 files — was
committed in `23986a5`. It has been removed from the working tree and the
index, and `.gitignore` now blocks `.conda/` and `.venv/`, **but the blobs
remain in history** and `.git` is still ~385 MB.

- [ ] Rewrite history with `git filter-repo --path charges/.conda --invert-paths`.
- [ ] **Coordinate with the repository owner (ND7996) before force-pushing** —
      this rewrites every downstream hash. Agree a time; have all
      collaborators re-clone afterwards.
- [ ] Check the history for other accidents while you are in there: existing
      commits are titled *"Fix accidental embedded repo"*, *"Fix invalid
      Windows filename"*, and 60-odd commits are named just `all`.

### EVB-12 · Make it citable

- [ ] Replace the absolute paths throughout `prep_scripts/` and
      `cluster_scripts/` (`/home/hp/nayanika/github/LmrR_EVB/…`,
      `/home/hp/results/LMRR/…`) with repo-relative paths plus a config file.
- [ ] Add `LICENSE` and `CITATION.cff`.
- [ ] Archive on Zenodo and cite the **DOI** in the paper, not a bare GitHub
      URL.
- [ ] Reconcile `README.md` against reality — it still describes a
      hydrazone-formation target and a GPX6 lineage that the paper does not use.

---

## Order of work

```
EVB-1  recover cluster data      ← start today; the data may be at risk
EVB-7  fix mapping from structures (can run in parallel)
   ↓
EVB-3  fix charges  ─┐
EVB-4  fix H12/Morse ─┼─> rerun affected variants ─> EVB-2 (A11L, A92E, N14A, N19A)
   ↓                 ─┘
EVB-5  harvest 5 replicas, SEMs
   ↓
EVB-6  decide which differences are real
   ↓
hand corrected mapping.csv + barriers + SEMs to the manuscript
```

`EVB-8/9` (QM decision and cleanup) and `EVB-11/12` (hygiene) run in parallel
throughout.

**Estimate: 2–4 weeks** if EVB-1 succeeds. **3–4 months** if the cluster data
is gone and the campaign must be rerun from scratch.
