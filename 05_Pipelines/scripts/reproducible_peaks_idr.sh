#!/usr/bin/env bash
# Fit IDR to one pair of independently ranked narrowPeak files.
set -euo pipefail
export LC_ALL=C

usage() {
    cat <<'HELP'
Usage: reproducible_peaks_idr.sh [options] rep1.narrowPeak rep2.narrowPeak

Fit the Python IDR model to two biological replicates from the same condition
and reference assembly. Supply complete ranked peak calls. Rank by narrowPeak
column 8 (-log10 p-value). An optional pooled call set defines candidate loci.
For three or more replicates, run each intended pair with a distinct output.

  -u FILE   Optional pooled narrowPeak file
  -i FLOAT  Maximum global IDR, in (0, 1] (default 0.05)
  -b FILE   Optional blacklist BED; discard any overlap after fitting
  -o FILE   Sorted ten-column narrowPeak output (default consensus.narrowPeak)
  -h        Print this help and exit

Dependencies: Bash, awk, sort, and the nboley/idr executable on PATH
(or specify its path in IDR_BIN). Blacklist filtering also requires bedtools.
The full model table, log, and plot use the output stem plus .tmp.idr.*.
Outputs with the same names are replaced after a successful run.

Example:
  reproducible_peaks_idr.sh -u pooled.narrowPeak -i 0.05 \
      -b blacklist.bed -o results/pair12.narrowPeak rep1.narrowPeak rep2.narrowPeak
HELP
}

fail() {
    echo "Error: $*" >&2
    exit 1
}

pooled=''
blacklist='none'
threshold=0.05
output=consensus.narrowPeak
while getopts ':u:b:i:o:h' option; do
    case "$option" in
        u) pooled=$OPTARG ;;
        b) blacklist=$OPTARG ;;
        i) threshold=$OPTARG ;;
        o) output=$OPTARG ;;
        h) usage; exit 0 ;;
        :) fail "Missing value for -$OPTARG" ;;
        *) fail "Unknown option -$OPTARG" ;;
    esac
done
shift "$((OPTIND - 1))"
[[ $# == 2 ]] || fail 'Exactly two replicate narrowPeak files are required.'
[[ ! "$1" -ef "$2" ]] || fail 'Replicates must be distinct files.'
awk -v t="$threshold" 'BEGIN {
    exit !(t ~ /^([0-9]+([.][0-9]*)?|[.][0-9]+)([eE][+-]?[0-9]+)?$/ && t+0 > 0 && t+0 <= 1)
}' || fail 'The global IDR threshold must be in (0, 1].'

idr_bin=${IDR_BIN:-idr}
command -v "$idr_bin" >/dev/null || fail "Cannot find IDR executable: $idr_bin"
inputs=("$1" "$2")
peak_list=()
if [[ -n "$pooled" ]]; then
    [[ ! "$pooled" -ef "$1" && ! "$pooled" -ef "$2" ]] || fail 'Pooled calls must be a separate file.'
    inputs+=("$pooled")
    peak_list=(--peak-list "$pooled")
fi
if [[ "$blacklist" != none ]]; then
    command -v bedtools >/dev/null || fail 'Blacklist filtering requires bedtools.'
    inputs+=("$blacklist")
fi

output_dir=$(dirname -- "$output")
output_name=$(basename -- "$output")
stem="$output_dir/${output_name%.*}.tmp.idr"
for input in "${inputs[@]}"; do
    [[ -f "$input" && -r "$input" ]] || fail "Cannot read input: $input"
    for target in "$output" "$stem.tsv" "$stem.log" "$stem.tsv.png"; do
        [[ ! "$target" -ef "$input" ]] || fail "Output would overwrite input: $input"
        [[ ! -d "$target" ]] || fail "Expected a file path: $target"
    done
done
mkdir -p -- "$output_dir"
work_dir=$(mktemp -d -- "$output_dir/.idr.XXXXXXXX")
trap 'rm -rf -- "$work_dir"' EXIT

# Preserve the complete model table and use global IDR for final selection.
"$idr_bin" --samples "$1" "$2" "${peak_list[@]}" \
    --input-file-type narrowPeak --rank p.value --soft-idr-threshold "$threshold" \
    --use-best-multisummit-IDR --output-file "$work_dir/model.tsv" \
    --log-output-file "$work_dir/model.log" --plot

# IDR reports -log10(global IDR) in column 12. Columns 1-10 are narrowPeak.
awk -v t="$threshold" 'BEGIN {OFS="\t"; cutoff=-log(t)/log(10)}
    NF < 12 {print "Error: incomplete IDR record" > "/dev/stderr"; exit 1}
    $12+0 >= cutoff {NF=10; print}
' "$work_dir/model.tsv" | sort -k1,1 -k2,2n -k3,3n > "$work_dir/selected"
if [[ "$blacklist" != none ]]; then
    bedtools intersect -v -a "$work_dir/selected" -b "$blacklist" > "$work_dir/final"
else
    mv -- "$work_dir/selected" "$work_dir/final"
fi

mv -- "$work_dir/model.tsv" "$stem.tsv"
mv -- "$work_dir/model.log" "$stem.log"
mv -- "$work_dir/model.tsv.png" "$stem.tsv.png"
mv -- "$work_dir/final" "$output"
