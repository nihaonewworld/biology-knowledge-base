#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

usage() {
    cat >&2 <<'EOF'
Usage:
  bash fixed_width_spm.sh GROUP REFERENCE.fa BLACKLIST.bed OUTDIR \
      SAMPLE1_summits.bed SAMPLE2_summits.bed [SAMPLE3_summits.bed ...]

Environment:
  EXTEND       Bases on each side of a one-base summit. Default: 250
  SPM_CUTOFF   Strict sample-level SPM cutoff. Default: 5
  MIN_REPS     Minimum supporting samples, or "majority". Default: 2

Inputs:
  MACS2 summit BED files with chromosome, start, end, name, and score.
  An uncompressed reference FASTA with a matching .fai index.
  A blacklist BED file in the same genome assembly.
EOF
    exit 2
}

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

(( $# >= 6 )) || usage

group=$1
reference=$2
blacklist=$3
outdir=$4
shift 4
summit_files=("$@")

extend=${EXTEND:-250}
cutoff=${SPM_CUTOFF:-5}
min_reps=${MIN_REPS:-2}
n_reps=${#summit_files[@]}

[[ $group =~ ^[A-Za-z0-9_-][A-Za-z0-9_.-]*$ ]] ||
    die "Invalid group name: $group"

[[ $extend =~ ^(0|[1-9][0-9]*)$ ]] ||
    die "EXTEND must be a nonnegative integer"

[[ $cutoff =~ ^([0-9]+([.][0-9]*)?|[.][0-9]+)([eE][+-]?[0-9]+)?$ ]] ||
    die "SPM_CUTOFF must be a nonnegative number"

if [[ $min_reps == majority ]]; then
    min_reps=$((n_reps / 2 + 1))
fi

[[ $min_reps =~ ^[1-9][0-9]*$ ]] ||
    die "MIN_REPS must be a positive integer or majority"
(( min_reps <= n_reps )) ||
    die "MIN_REPS exceeds the number of biological replicates"

[[ -r $reference && -r ${reference}.fai ]] ||
    die "A readable FASTA and matching .fai index are required"
[[ -r $blacklist ]] || die "Cannot read blacklist: $blacklist"

width=$((2 * extend + 1))
mkdir -p -- "$outdir"
work=$(mktemp -d -- "$outdir/.fixed_width_spm.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

# Use the .fai for sequence lengths and reference chromosome order.
# Include chrY at this stage because it contributes to the SPM denominator.
gawk 'BEGIN {OFS="\t"}
    $1 ~ /^chr([1-9][0-9]*|X|Y)$/ {print $1, $2}
' "${reference}.fai" > "$work/chrom.sizes"

[[ -s $work/chrom.sizes ]] ||
    die "No UCSC-style nuclear chromosomes found in the FASTA index"

# Read BED5: chromosome, start, end, name, score.
# Select non-overlapping equal-width windows in descending score order.
# For equal scores, prefer the leftmost window, then stable input order.
#
# A fixed-width bin can contain at most one accepted window start.
# Only the current bin and its two neighbors can contain a conflicting start.
select_representatives() {
    local input=$1
    local output=$2

    sort -s -k5,5gr -k1,1 -k2,2n "$input" |
        gawk -v width="$width" '
        {
            chrom = $1
            left = $2 + 0
            bin = int(left / width)
            overlaps = 0

            for (near = bin - 1; near <= bin + 1; near++) {
                key = chrom SUBSEP near
                if (key in accepted_start) {
                    other = accepted_start[key]
                    if (left < other + width && other < left + width) {
                        overlaps = 1
                        break
                    }
                }
            }

            if (!overlaps) {
                accepted_start[chrom SUBSEP bin] = left
                print
            }
        }' |
        sort -k1,1 -k2,2n > "$output"
}

declare -a samples=()
declare -a sample_beds=()
declare -A seen_samples=()

for input in "${summit_files[@]}"; do
    [[ -r $input ]] || die "Cannot read summit file: $input"

    sample=${input##*/}
    sample=${sample%_summits.bed}
    [[ $sample =~ ^[A-Za-z0-9_-][A-Za-z0-9_.-]*$ ]] ||
        die "Invalid sample name: $sample"
    [[ -z ${seen_samples[$sample]+present} ]] ||
        die "Duplicate sample name: $sample"

    seen_samples[$sample]=1
    samples+=("$sample")
    prefix="$work/sample.${#samples[@]}"

    # Extend each one-base BED summit without clipping chromosome ends.
    gawk -v d="$extend" '
        BEGIN {FS=OFS="\t"}
        ARGIND == 1 {size[$1]=$2; next}
        /^#/ || /^track[ \t]/ || /^browser[ \t]/ || NF==0 {next}
        {
            if (NF < 5 || $2 !~ /^[0-9]+$/ || $3 !~ /^[0-9]+$/ ||
                $3 != $2 + 1 || $5 !~ /^([0-9]+([.][0-9]*)?|[.][0-9]+)([eE][+-]?[0-9]+)?$/) {
                print "Invalid MACS2 summit at " FILENAME ":" FNR > "/dev/stderr"
                exit 1
            }

            left = $2 - d
            right = $3 + d
            if (($1 in size) && left >= 0 && right <= size[$1])
                print $1, left, right, $4, $5
        }
    ' "$work/chrom.sizes" "$input" > "$prefix.windows.bed"

    if [[ -s $blacklist && -s $prefix.windows.bed ]]; then
        bedtools intersect -v \
            -a "$prefix.windows.bed" -b "$blacklist" \
            > "$prefix.clean.bed"
    else
        cp -- "$prefix.windows.bed" "$prefix.clean.bed"
    fi

    # Resolve overlaps before calculating the sample-level denominator.
    select_representatives "$prefix.clean.bed" "$prefix.selected.bed"
    total=$(gawk '{s += $5} END {printf "%.17g", s+0}' "$prefix.selected.bed")

    gawk -v total="$total" '
        BEGIN {FS=OFS="\t"}
        total > 0 {
            printf "%s\t%s\t%s\t%s\t%.17g\n", $1,$2,$3,$4,1e6*$5/total
        }
    ' "$prefix.selected.bed" > "$prefix.spm.bed"

    sample_beds+=("$prefix.spm.bed")
done

# Select group representatives using sample-level SPM as the ranking score.
cat -- "${sample_beds[@]}" > "$work/group.pool.bed"
select_representatives "$work/group.pool.bed" "$work/group.selected.bed"

gawk -v cutoff="$cutoff" '$5+0 > cutoff' \
    "$work/group.selected.bed" > "$work/candidates.bed"

# For each representative, extract the maximum overlapping SPM per sample.
# Use intersect rather than formatting the maximum to a fixed decimal precision.
declare -a score_columns=()

for index in "${!samples[@]}"; do
    sample_bed=${sample_beds[$index]}
    column="$work/column.$index"
    score_columns+=("$column")

    if [[ ! -s $sample_bed || ! -s $work/candidates.bed ]]; then
        gawk '{print 0}' "$work/candidates.bed" > "$column"
        continue
    fi

    bedtools intersect -sorted -loj \
        -a "$work/candidates.bed" -b "$sample_bed" |
        gawk '
        BEGIN {FS="\t"}
        {
            key = $1 SUBSEP $2 SUBSEP $3
            if (NR > 1 && key != previous) {
                printf "%.17g\n", maximum
                maximum = 0
            }
            if ($6 != "." && $10+0 > maximum)
                maximum = $10+0
            previous = key
        }
        END {if (NR) printf "%.17g\n", maximum+0}
        ' > "$column"
done

# Columns: chrom, start, end, source name, representative SPM, sample SPMs.
paste "$work/candidates.bed" "${score_columns[@]}" |
    gawk -v k="$min_reps" -v cutoff="$cutoff" '
    BEGIN {FS=OFS="\t"}
    {
        support = 0
        for (i=6; i<=NF; i++)
            if ($i+0 > cutoff) support++
        if (support >= k) print $0, support
    }' > "$work/supported.tsv"

# Rescale retained scores within the group before chrY and N filtering.
group_total=$(gawk '{s += $5} END {printf "%.17g", s+0}' "$work/supported.tsv")

# Sort by reference order and assign stable peak IDs.
gawk 'BEGIN {FS=OFS="\t"}
    ARGIND == 1 {rank[$1]=FNR; next}
    {print rank[$1], $0}
' "$work/chrom.sizes" "$work/supported.tsv" |
    sort -k1,1n -k3,3n |
    cut -f2- |
    gawk -v group="$group" -v total="$group_total" '
    BEGIN {FS=OFS="\t"}
    {
        peak_id = group "_" NR
        if ($1 == "chrY") next

        printf "%s\t%s\t%s\t%s\t%.17g\t%s\t%s",
               $1,$2,$3,peak_id,1e6*$5/total,$5,$NF
        for (i=6; i<NF; i++) printf "\t%s", $i
        printf "\n"
    }' > "$work/before_N.tsv"

# Extract reference sequences in BED order and exclude windows containing N.
if [[ -s $work/before_N.tsv ]]; then
    cut -f1-3 "$work/before_N.tsv" > "$work/sequence_regions.bed"
    bedtools getfasta -fi "$reference" -bed "$work/sequence_regions.bed" \
        -tab -fo "$work/sequences.tsv"

    paste "$work/before_N.tsv" "$work/sequences.tsv" |
        gawk -v fields="$((7 + n_reps))" -v width="$width" '
        BEGIN {FS=OFS="\t"}
        {
            expected = $1 ":" $2 "-" $3
            if (NF != fields+2 || $(fields+1) != expected || length($NF) != width) {
                print "FASTA/BED mismatch at " expected > "/dev/stderr"
                exit 1
            }
            if (toupper($NF) !~ /N/) {
                NF = fields
                print
            }
        }' > "$work/final.tsv"
else
    : > "$work/final.tsv"
fi

# BED4 stores coordinates and stable IDs. Full-precision scores are in the TSV.
cut -f1-4 "$work/final.tsv" > "$work/final.bed"

{
    printf 'chrom\tstart\tend\tpeak_id\tgroup_rescaled_spm\trepresentative_spm\tn_supported'
    printf '\t%s' "${samples[@]}"
    printf '\n'
    cat "$work/final.tsv"
} > "$work/support.tsv"

mv -- "$work/final.bed" "$outdir/$group.high_confidence.bed"
mv -- "$work/support.tsv" "$outdir/$group.support.tsv"