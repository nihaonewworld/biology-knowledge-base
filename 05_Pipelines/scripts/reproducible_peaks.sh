#!/usr/bin/env bash
# Select reproducible peaks for one condition using BEDTools.
set -euo pipefail
export LC_ALL=C

usage() {
    cat <<'HELP'
Usage: reproducible_peaks.sh METHOD REP1 REP2 [REP3 ...] -o FILE [OPTIONS]

Supply one independently called peak file per biological replicate, using
the same genome assembly. BED coordinates are zero-based, end-exclusive.
Inputs can be unsorted or gzip-compressed (.gz). Strand is ignored.
Requires Bash 4+, BEDTools, awk, sort, paste, and gzip for compressed inputs.

Methods:
  pair      Exactly two replicates. Require reciprocal overlap of individual
            calls and write distinct intersection coordinates as BED3.
  coverage  Write merged BED3 segments covered by at least K replicates.
            Overlapping peaks from one replicate contribute only one vote.
  pooled    Select pooled calls covered by at least K replicates. For each
            replicate, use the fraction of the pooled interval covered by
            its union of calls. Preserve all columns of accepted pooled calls.
  summit    Use narrowPeak column 10 as a zero-based offset. Build windows
            [summit - floor(width/2), start + width), skipping chromosome-edge
            overflows and missing offsets or p-values (-1). In each replicate,
            retain the largest column-8 score per touching/overlapping cluster.
            Normalize these scores to one million per replicate, filter by SPM,
            and require reciprocal support from K replicates (including self).
            Keep the highest SPM per final cluster; ties prefer the leftmost
            window, then the name. Output TSV: chrom, start, end, name, SPM.

Options:
  -o, --output FILE        Required plain-text output, replaced on success
      --blacklist FILE     Exclude whole calls (summit: windows) overlapping BED
  -k, --min-replicates K   Required votes, 1 to N (default 2; except pair)
  -f, --fraction FLOAT     Minimum fraction in (0,1] (default 0.5; except coverage)
      --pooled FILE        Calls from pooled reads (required for pooled)
      --chrom-sizes FILE   Chromosome names and lengths (required for summit)
      --width BP           Exact summit window width (default 500)
      --min-spm FLOAT      Minimum score per million (default 3; summit only)
  -h, --help               Print this guide

Examples (from the scripts directory):
  ./reproducible_peaks.sh pair a.bed b.bed -f 0.5 -o shared.bed
  ./reproducible_peaks.sh coverage a.bed b.bed c.bed -k 2 -o shared_bases.bed
  ./reproducible_peaks.sh pooled a.bed b.bed --pooled combined.bed -o supported.bed
  ./reproducible_peaks.sh summit a.narrowPeak b.narrowPeak --chrom-sizes hg38.sizes \
      --blacklist blacklist.bed --width 500 --min-spm 3 -o summits.tsv

For rank-based IDR use reproducible_peaks_idr.sh -h.
The alternative Python implementation is reproducible_peaks.py.
HELP
}

fail() { echo "Error: $*" >&2; exit 1; }

method=${1:-}
case "$method" in
    -h|--help) usage; exit 0 ;;
    pair|coverage|pooled|summit) shift ;;
    *) usage >&2; exit 2 ;;
esac

replicates=()
output=''
blacklist=''
pooled=''
chrom_sizes=''
min_replicates=2
fraction=0.5
width=500
min_spm=3
while (( $# )); do
    case "$1" in
        -h|--help) usage; exit 0 ;;
        --) shift; replicates+=("$@"); break ;;
        -o|--output|--blacklist|-k|--min-replicates|-f|--fraction|--pooled|--chrom-sizes|--width|--min-spm)
            [[ -n ${2:-} ]] || fail "Missing value for $1"
            case "$1" in
                -o|--output) output=$2 ;;
                --blacklist) blacklist=$2 ;;
                -k|--min-replicates)
                    [[ $method != pair ]] || fail "$1 does not apply to pair"
                    min_replicates=$2 ;;
                -f|--fraction)
                    [[ $method != coverage ]] || fail "$1 does not apply to coverage"
                    fraction=$2 ;;
                --pooled)
                    [[ $method == pooled ]] || fail "$1 requires pooled"
                    pooled=$2 ;;
                --chrom-sizes|--width|--min-spm)
                    [[ $method == summit ]] || fail "$1 requires summit"
                    case "$1" in
                        --chrom-sizes) chrom_sizes=$2 ;;
                        --width) width=$2 ;;
                        --min-spm) min_spm=$2 ;;
                    esac ;;
            esac
            shift 2 ;;
        -*) fail "Unknown option: $1" ;;
        *) replicates+=("$1"); shift ;;
    esac
done

count=${#replicates[@]}
(( count >= 2 )) || fail 'Supply at least two replicate files.'
[[ $method != pair || $count == 2 ]] || fail 'Pair requires exactly two replicates.'
[[ $method != pooled || -n $pooled ]] || fail 'Pooled requires --pooled.'
[[ $method != summit || -n $chrom_sizes ]] || fail 'Summit requires --chrom-sizes.'
[[ -n $output && ! -d $output ]] || fail 'Supply a file path with --output.'
[[ $min_replicates =~ ^[1-9][0-9]*$ && $min_replicates -le $count ]] || fail 'Invalid replicate count.'
[[ $width =~ ^[1-9][0-9]*$ ]] || fail 'Window width must be a positive integer.'
number='^([0-9]+([.][0-9]*)?|[.][0-9]+)([eE][+-]?[0-9]+)?$'
[[ $fraction =~ $number && $min_spm =~ $number ]] || fail 'Invalid numeric cutoff.'
awk -v f="$fraction" 'BEGIN {exit !(f+0 > 0 && f+0 <= 1)}' || fail 'Fraction must be in (0, 1].'
command -v bedtools >/dev/null || fail 'Add bedtools to PATH before running.'

inputs=("${replicates[@]}")
for path in "$pooled" "$blacklist" "$chrom_sizes"; do
    if [[ -n $path ]]; then inputs+=("$path"); fi
done
for ((i = 0; i < ${#inputs[@]}; i++)); do
    path=${inputs[i]}
    [[ -f $path && -r $path ]] || fail "Cannot read file: $path"
    [[ ! $path -ef $output ]] || fail "Output would overwrite input: $path"
    for ((j = 0; j < i; j++)); do
        [[ ! $path -ef ${inputs[j]} ]] || fail "Duplicate input: $path"
    done
done

output_dir=$(dirname -- "$output")
mkdir -p -- "$output_dir"
work=$(mktemp -d -- "$output_dir/.reproducible_peaks.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

read_rows() {
    if [[ $1 == *.gz ]]; then gzip -dc -- "$1"; else cat -- "$1"; fi
}

# Normalize whitespace and report malformed intervals before invoking BEDTools.
read_bed() {
    read_rows "$1" | awk -v path="$1" 'BEGIN {OFS="\t"}
        !NF || $1 ~ /^#/ || $1 == "track" || $1 == "browser" {next}
        NF < 3 || $2 !~ /^[0-9]+$/ || $3 !~ /^[0-9]+$/ || $2+0 >= $3+0 {
            print path ":" NR ": invalid BED interval" > "/dev/stderr"; exit 1
        }
        {$1=$1; print}'
}

sort_bed() { sort -k1,1 -k2,2n -k3,3n; }

exclude_blacklist() {
    if [[ -s $work/blacklist ]]; then
        bedtools intersect -v -a stdin -b "$work/blacklist"
    else
        cat
    fi
}

# Keep BEDTools inputs at three columns; candidate annotations may be arbitrary.
if [[ -n $blacklist ]]; then read_bed "$blacklist" | cut -f1-3 > "$work/blacklist"; fi

best_in_clusters() {
    bedtools cluster -i stdin | awk 'BEGIN {FS=OFS="\t"}
        NR == 1 || $6 != cluster {
            if (NR > 1) print best
            cluster=$6; score=-1
        }
        $5+0 > score {score=$5+0; best=$1 OFS $2 OFS $3 OFS $4 OFS $5}
        END {if (NR) print best}'
}

prepare_summits() {
    local input=$1 selected=$2 total
    read_bed "$input" | awk -v sizes="$work/sizes" -v path="$input" -v width="$width" '
        BEGIN {
            OFS="\t"
            while ((getline < sizes) > 0) lengths[$1]=$2
            close(sizes)
        }
        NF < 10 || !($1 in lengths) || $3+0 > lengths[$1]+0 ||
        $10 !~ /^(-1|[0-9]+)$/ ||
        $8 !~ /^-?([0-9]+([.][0-9]*)?|[.][0-9]+)([eE][+-]?[0-9]+)?$/ ||
        ($8+0 < 0 && $8+0 != -1) || $10+0 >= $3-$2 {
            print path ":" NR ": invalid narrowPeak or chromosome size" > "/dev/stderr"; exit 1
        }
        $10+0 == -1 || $8+0 == -1 {next}
        {
            start=$2+$10-int(width/2); end=start+width
            if (start >= 0 && end <= lengths[$1]) print $1,start,end,$4,$8
        }' | exclude_blacklist | sort_bed | best_in_clusters > "$work/clustered"
    total=$(awk '{sum+=$5} END {printf "%.17g",sum}' "$work/clustered")
    awk -v total="$total" -v cutoff="$min_spm" 'BEGIN {FS=OFS="\t"}
        total > 0 {
            spm=$5/total*1000000
            if (spm >= cutoff) print $1,$2,$3,$4,sprintf("%.17g",spm)
        }' "$work/clustered" > "$selected"
}

if [[ $method == summit ]]; then
    read_rows "$chrom_sizes" | awk 'BEGIN {OFS="\t"}
        !NF || $1 ~ /^#/ {next}
        NF < 2 || seen[$1]++ || $2 !~ /^[0-9]+$/ || $2+0 <= 0 {
            print "Invalid chromosome size at line " NR > "/dev/stderr"; exit 1
        }
        {print $1,$2}' > "$work/sizes"
fi

samples=()
nonempty=()
for input in "${replicates[@]}"; do
    sample="$work/rep.${#samples[@]}.bed"
    if [[ $method == summit ]]; then
        prepare_summits "$input" "$sample"
    else
        read_bed "$input" | cut -f1-3 | exclude_blacklist | sort_bed > "$sample"
        if [[ $method != pair ]]; then
            bedtools merge -i "$sample" > "$work/union"
            mv -- "$work/union" "$sample"
        fi
    fi
    samples+=("$sample")
    if [[ -s $sample ]]; then nonempty+=("$sample"); fi
done

select_coverage() {
    # multiinter needs multiple nonempty files; handle singleton support directly.
    if (( ${#nonempty[@]} < min_replicates )); then return 0; fi
    if (( ${#nonempty[@]} == 1 )); then cat -- "${nonempty[0]}"; return; fi
    bedtools multiinter -i "${nonempty[@]}" |
        awk -v k="$min_replicates" 'BEGIN {OFS="\t"} $4 >= k {print $1,$2,$3}' |
        bedtools merge -i stdin
}

select_candidates() {
    local sample vote
    local -a votes=()
    # Keep full rows outside BEDTools. Row order identifies candidates even
    # when names or coordinates occur more than once.
    if [[ $method == pooled ]]; then
        read_bed "$pooled" | sort_bed > "$work/all"
        cut -f1-3 "$work/all" | awk 'BEGIN {OFS="\t"} {print $0,NR}' |
            exclude_blacklist | cut -f4 > "$work/keep"
        awk 'FILENAME == ARGV[1] {keep[$1]=1; next} FNR in keep' \
            "$work/keep" "$work/all" > "$work/candidates"
    else
        cat -- "${samples[@]}" | sort_bed | uniq > "$work/candidates"
    fi
    [[ -s $work/candidates ]] || return 0
    cut -f1-3 "$work/candidates" > "$work/coords"
    for sample in "${nonempty[@]}"; do
        vote="$work/vote.${#votes[@]}"
        if [[ $method == pooled ]]; then
            # Compare covered bases with interval length before rounding.
            bedtools coverage -sorted -a "$work/coords" -b "$sample" |
                awk -v f="$fraction" '{print ($5/$6 >= f+0 ? 1 : 0)}' > "$vote"
        else
            bedtools intersect -sorted -c -r -f "$fraction" -a "$work/coords" -b "$sample" |
                awk '{print ($4 > 0 ? 1 : 0)}' > "$vote"
        fi
        votes+=("$vote")
    done
    (( ${#votes[@]} >= min_replicates )) || return 0
    paste "${votes[@]}" | awk -v k="$min_replicates" '{
        sum=0; for (i=1; i<=NF; i++) sum+=$i
        print (sum >= k ? 1 : 0)
    }' > "$work/support"
    paste "$work/support" "$work/candidates" | awk -F '\t' '$1 == 1' | cut -f2-
}

case "$method" in
    pair)
        bedtools intersect -sorted -a "${samples[0]}" -b "${samples[1]}" -r -f "$fraction" |
            sort_bed | uniq > "$work/result" ;;
    coverage) select_coverage > "$work/result" ;;
    pooled) select_candidates > "$work/result" ;;
    summit)
        select_candidates | best_in_clusters |
            awk 'BEGIN {FS=OFS="\t"} {print $1,$2,$3,$4,sprintf("%.12g",$5)}' > "$work/result" ;;
esac

# Rename on the destination filesystem only after the whole pipeline succeeds.
mv -- "$work/result" "$output"
