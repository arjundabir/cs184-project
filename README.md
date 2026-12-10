# Ranking Candidate Wound-Healing Genes Using Protein Interaction Networks

CS 184A/284A (AI in Biology and Medicine), UC Irvine, Fall 2026.

**Team:** Isha Jambhekar · Suhas Pendekanti · Arjun Dabir

## Files

- `project.ipynb` - the whole project: data processing, models, results and candidate genes. Runs in about 30 seconds using the saved results in `results/`.
- `project.html` - the notebook exported with all outputs.
- `requirements.txt` - Python packages used.
- `scripts/get_data.sh` - downloads the raw TiRe, BioGRID and MANE files into `data/raw/`.
- `data/README.md` - data sources, versions and the counts we checked.
- `data/processed/tire_records.csv` - the 384 TiRe records with corrected Entrez IDs.
- `data/processed/tire_positives.csv` - the 327 TiRe genes used as positives.
- `data/processed/genes.csv.gz` - one row per network gene (20,890) with Entrez ID, symbol, degree and TiRe label.
- `data/processed/edges.npz` - the 989,498 BioGRID interactions as pairs of gene indices.
- `data/processed/biogrid_filter_counts.json` - BioGRID row counts after each filtering step.
- `results/<model>_cv.csv` - cross-validation AP for every hyperparameter setting in each split.
- `results/<model>_test.csv` - test metrics for each of the 10 splits.
- `results/<model>_curves.npy` - recall curves on the test genes.
- `results/candidates_top50.csv` - top 50 candidate genes from the final MLP.
- `results/figures/` - figures saved by the notebook.

The raw data isn't committed (BioGRID is about 180 MB). If it's in `data/raw/` the notebook rebuilds `data/processed/` from it, otherwise it just loads `data/processed/`. Deleting `results/` makes the notebook retrain every model, which takes about 30 minutes.
