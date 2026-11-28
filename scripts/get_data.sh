#!/usr/bin/env bash
# Fetch and organize raw datasets into data/raw/ with consistent names.
#
# Usage (from the repo root, on your own machine):
#   bash scripts/get_data.sh            # use files already in ~/Downloads if present, else download
#   bash scripts/get_data.sh --download # always download fresh copies
#
# Sources and versions are pinned so everyone on the team gets identical inputs.
# Raw files are git-ignored (BioGRID alone is ~180 MB zipped). See data/README.md.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RAW="$REPO_ROOT/data/raw"
DL="${DOWNLOADS_DIR:-$HOME/Downloads}"
FORCE_DOWNLOAD=0
[[ "${1:-}" == "--download" ]] && FORCE_DOWNLOAD=1

BIOGRID_VER="5.0.263"
MANE_VER="1.5"

mkdir -p "$RAW/tire" "$RAW/biogrid" "$RAW/mane"

# fetch <original_filename> <url> <destination_path>
# Uses ~/Downloads/<original_filename> (or the newest "<name> (N).ext" copy) when present.
fetch() {
  local orig="$1" url="$2" dest="$3"
  if [[ -s "$dest" ]]; then
    echo "  ok      $(basename "$dest") (already present)"
    return
  fi
  if [[ $FORCE_DOWNLOAD -eq 0 ]]; then
    local stem="${orig%.*}" ext="${orig##*.}" found=""
    # Chrome names duplicates "name (1).ext"; pick the newest match.
    found="$(ls -t "$DL/$orig" "$DL/$stem ("*")."$ext 2>/dev/null | head -n1 || true)"
    if [[ -n "$found" && -s "$found" ]]; then
      cp "$found" "$dest"
      echo "  copied  $(basename "$dest")  <- ~/Downloads/$(basename "$found")"
      return
    fi
  fi
  echo "  fetch   $(basename "$dest")  <- $url"
  curl -fL --retry 3 -o "$dest.part" "$url"
  mv "$dest.part" "$dest"
}

echo "== TiRe (Tissue Repair DB, wound-healing build 2.0) =="
fetch "all_species.zip" \
  "https://s3-eu-west-1.amazonaws.com/tissuerepair/all_species.zip" \
  "$RAW/tire/tire_wound_healing_all_species_build2.0.zip"
fetch "human_entries.zip" \
  "https://s3-eu-west-1.amazonaws.com/tissuerepair/human_entries.zip" \
  "$RAW/tire/tire_wound_healing_human_entries_build2.0.zip"

echo "== BioGRID ${BIOGRID_VER} (all organisms, TAB3) =="
fetch "BIOGRID-ORGANISM-${BIOGRID_VER}.tab3.zip" \
  "https://downloads.thebiogrid.org/Download/BioGRID/Release-Archive/BIOGRID-${BIOGRID_VER}/BIOGRID-ORGANISM-${BIOGRID_VER}.tab3.zip" \
  "$RAW/biogrid/biogrid_all_organisms_tab3_v${BIOGRID_VER}.zip"

echo "== NCBI RefSeq MANE Select v${MANE_VER} (GRCh38) =="
MANE_BASE="https://ftp.ncbi.nlm.nih.gov/refseq/MANE/MANE_human/release_${MANE_VER}"
fetch "MANE.GRCh38.v${MANE_VER}.summary.txt.gz" \
  "$MANE_BASE/MANE.GRCh38.v${MANE_VER}.summary.txt.gz" \
  "$RAW/mane/mane_grch38_v${MANE_VER}_summary.txt.gz"
fetch "MANE.GRCh38.v${MANE_VER}.refseq_rna.fna.gz" \
  "$MANE_BASE/MANE.GRCh38.v${MANE_VER}.refseq_rna.fna.gz" \
  "$RAW/mane/mane_grch38_v${MANE_VER}_refseq_rna.fna.gz"
fetch "MANE.GRCh38.v${MANE_VER}.refseq_rna.gbff.gz" \
  "$MANE_BASE/MANE.GRCh38.v${MANE_VER}.refseq_rna.gbff.gz" \
  "$RAW/mane/mane_grch38_v${MANE_VER}_refseq_rna.gbff.gz"

echo "== Extracting =="
# TiRe: small; unpack each zip into its own folder.
for z in "$RAW"/tire/*.zip; do
  d="${z%.zip}"
  mkdir -p "$d" && unzip -oq "$z" -d "$d"
  echo "  tire    $(basename "$d")/: $(ls "$d" | tr '\n' ' ')"
done

# BioGRID: pull out only the human file from the all-organism archive.
HUMAN_TAB3="$RAW/biogrid/biogrid_human_tab3_v${BIOGRID_VER}.txt"
if [[ ! -s "$HUMAN_TAB3" ]]; then
  member="BIOGRID-ORGANISM-Homo_sapiens-${BIOGRID_VER}.tab3.txt"
  unzip -p "$RAW/biogrid/biogrid_all_organisms_tab3_v${BIOGRID_VER}.zip" "$member" > "$HUMAN_TAB3"
fi
echo "  biogrid $(basename "$HUMAN_TAB3"): $(wc -l < "$HUMAN_TAB3" | tr -d ' ') lines"

echo "== Checksums -> data/raw/CHECKSUMS.md5 =="
( cd "$RAW" && find . -type f ! -name 'CHECKSUMS.md5' ! -name '.gitkeep' | sort | xargs md5sum 2>/dev/null \
  || find . -type f ! -name 'CHECKSUMS.md5' ! -name '.gitkeep' | sort | xargs md5 -r ) > "$RAW/CHECKSUMS.md5"
echo "Done. Raw data is in data/raw/."
