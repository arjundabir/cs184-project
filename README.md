# Ranking Candidate Wound-Healing Genes Using Protein Interaction Networks

CS 184A/284A (AI in Biology and Medicine), UC Irvine, Fall 2026.

**Team:** Isha Jambhekar · Suhas Pendekanti · Arjun Dabir

## Question

Can simple learned models (logistic regression, kNN, a one-hidden-layer MLP) rank held-out skin wound-healing genes better than the hypergeometric network test used in the original TiRe paper?

- **Labels:** human orthologs of genes in the TiRe database (327 protein-coding positives after ID cleanup). All other genes are unlabeled, not negative.
- **Network:** BioGRID 5.0.263 physical interactions between human proteins.
- **Core features per gene:** (1) number of distinct interaction partners, (2) number of partners that are TiRe genes, counted from training labels only.
- **Extensions:** (a) TiRe genes reached in 2+ interaction steps, (b) codon frequencies from MANE Select coding sequences (whole sequence vs. first/middle/last thirds).
- **Evaluation:** stratified 75/25 gene split repeated over seeds, 5-fold CV for tuning; held-out TiRe genes in top 20, recall in top 1% / 5%, and average precision.

## Layout

```
project.ipynb        # all project work; rebuilds from data/raw if present, else loads data/processed (~10 s)
src/                 # all code we wrote or adapted (required in the submission)
scripts/get_data.sh  # fetch + rename raw datasets into data/raw/
data/raw/            # raw downloads (git-ignored), see data/README.md
data/processed/      # small derived files the notebook loads (committed, under 5 MB total)
models/              # trained models saved offline so the notebook stays fast
results/             # cached CV/test results per model (delete to recompute, ~12 min) + candidate genes
```

## Results (10 random 75/25 splits, test genes only)

| Method | Top-20 hits | Recall@1% | AP |
|---|---|---|---|
| Logistic regression | 3.4 ± 1.4 | 0.077 | 0.060 |
| kNN (k≈1000) | 3.8 ± 1.9 | 0.093 | 0.071 |
| Hypergeometric test (TiRe paper) | 4.7 ± 1.3 | 0.112 | 0.095 |
| **MLP (1 hidden layer)** | **5.0 ± 0.7** | **0.118** | **0.097** |

Random ranking: 0.3 top-20 hits, AP ≈ 0.016. The notebook runs end to end in under 20 s using the cached results.

## Setup

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
bash scripts/get_data.sh
```

## Submission checklist (from the course final report template)

One teammate submits `FinalReport.pdf` (6–8 pages, plus an optional appendix) and `project.zip`. The zip holds one directory, `project/`, containing:

- [ ] `README` with a one-line description of each file
- [ ] `project.ipynb`, runnable as-is in under 1 minute (train offline, load saved models)
- [ ] `project.html`, the notebook exported with all outputs
- [ ] the data files the notebook needs, **5 MB total or less**
- [ ] `src/` with every script or module we wrote or adapted
- [ ] Report and code docs say which code we wrote and which came from others
