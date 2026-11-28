# Data

**Rule: `data/raw/` is read-only.** Files there are byte-identical copies of the original downloads (renamed only; the extracted `.xlsx`/`.txt` files are exact archive members, see `CHECKSUMS.md5`). All cleaning, ID fixes, filtering and merging happen in the preprocessing code in `src/`, which writes its outputs to `data/processed/`.

Raw files live in `data/raw/` and are **not committed** (BioGRID is ~180 MB zipped). Run `bash scripts/get_data.sh` from the repo root to fetch them; it copies matching files from `~/Downloads` if you already downloaded them in a browser, otherwise it downloads them.

Small derived files that `project.ipynb` loads go in `data/processed/` and **are committed**. The course caps submitted data at **5 MB total**, so keep `data/processed/` under that.

## Sources (pinned versions)

| Dataset | Version | Original file | Saved as (`data/raw/...`) | Use |
|---|---|---|---|---|
| TiRe: Tissue Repair database, skin wound-healing genes ([tiredb.org/download](https://www.tiredb.org/download/)) | Build 2.0 | `all_species.zip` | `tire/tire_wound_healing_all_species_build2.0.zip` (+ unzipped folder) | Positive labels: 384 entries, 4 species, 330 unique human-ortholog Entrez IDs |
| TiRe, human entries only | Build 2.0 | `human_entries.zip` | `tire/tire_wound_healing_human_entries_build2.0.zip` (+ unzipped folder) | Cross-check of the human subset |
| BioGRID, all organisms, TAB3 ([release archive](https://downloads.thebiogrid.org/BioGRID/Release-Archive/BIOGRID-5.0.263/)) | 5.0.263 | `BIOGRID-ORGANISM-5.0.263.tab3.zip` | `biogrid/biogrid_all_organisms_tab3_v5.0.263.zip` | Archive only |
| BioGRID, *Homo sapiens* (extracted from the archive above) | 5.0.263 | `BIOGRID-ORGANISM-Homo_sapiens-5.0.263.tab3.txt` | `biogrid/biogrid_human_tab3_v5.0.263.txt` | Protein–protein interaction network |
| NCBI RefSeq MANE Select summary ([FTP](https://ftp.ncbi.nlm.nih.gov/refseq/MANE/MANE_human/release_1.5/)) | v1.5, GRCh38 | `MANE.GRCh38.v1.5.summary.txt.gz` | `mane/mane_grch38_v1.5_summary.txt.gz` | Maps Entrez Gene ID ↔ MANE transcript |
| MANE Select transcript sequences | v1.5 | `MANE.GRCh38.v1.5.refseq_rna.fna.gz` | `mane/mane_grch38_v1.5_refseq_rna.fna.gz` | mRNA sequences (extension 2) |
| MANE Select GenBank records | v1.5 | `MANE.GRCh38.v1.5.refseq_rna.gbff.gz` | `mane/mane_grch38_v1.5_refseq_rna.gbff.gz` | CDS coordinates within each transcript, for codon counts (extension 2) |

`get_data.sh` also writes `data/raw/CHECKSUMS.md5` so teammates can confirm they have identical files.

## Verified counts (checked 2026-11-27 on the files above)

| Check | Result |
|---|---|
| TiRe `all_species.xlsx` | 384 rows × 15 cols. Mouse 319, Rat 39, Human 14, Pig 12 |
| TiRe `Human ortholog Entrez ID` | 327 unique, **3 blank**, and **7 that point to the wrong gene** (e.g., KIT listed as 652799 instead of 3815; also HSPB1, FGF7, MIF, TNXB, TMSB4X, HLA-DRB1) |
| TiRe `Human ortholog HGNC ID` | 330 unique (the proposal's "330" counts these). HGNC IDs agree with the listed symbols. |
| Mapping used in `project.ipynb` | HGNC ID → Entrez via the MANE summary. Fills the 2 blanks (EPPK1, LGALS3BP), fixes the 7, and drops 3 non-protein-coding records (CMAH pseudogene, MIR21, MIR155). |
| Usable positives | **327** human protein-coding genes, **all 327 in the BioGRID network** (computed in the notebook; raw file unchanged) |
| BioGRID human TAB3 | 1,441,421 rows: physical 1,420,300, genetic 21,121 |
| Human–human physical rows | 1,306,992 → **989,498** unique undirected non-self Entrez pairs covering **20,890** genes |

Note: the TiRe HGNC column header has a double space: `"Human ortholog  HGNC ID"`. The `.xlsx` files are unzipped with `__MACOSX/` folders; ignore those.

## Processing notes (from the proposal)

- **BioGRID filtering:** keep rows where both interactors are human (`Organism ID Interactor A/B == 9606`) and `Experimental System Type == "physical"`. Drop self-interactions, then collapse to unordered unique Entrez ID pairs.
- **Join key:** Entrez Gene ID. TiRe gives the human ortholog's Entrez ID for every entry. BioGRID TAB3 has `Entrez Gene Interactor A/B`.
- **Labels:** 1 = human ortholog appears in TiRe. 0 = unlabeled (not confirmed negative).
- **Leakage rule:** "number of TiRe partners" must be recomputed using **training labels only** inside every split and CV fold.
- **Codon features (extension 2):** use the CDS range from the `.gbff` record, not the full mRNA in `.fna` (which includes UTRs).

## Citations

- Yanai H, Budovsky A, Tacutu R, et al. Tissue repair genes: the TiRe database and its implication for skin wound healing. *Oncotarget* 7(16):21145–55 (2016).
- Oughtred R, et al. The BioGRID database: a comprehensive biomedical resource of curated protein, genetic, and chemical interactions. *Protein Science* 30:187–200 (2021).
- Morales J, et al. A joint NCBI and EMBL-EBI transcript set for clinical genomics and research (MANE). *Nature* 604:310–315 (2022).
